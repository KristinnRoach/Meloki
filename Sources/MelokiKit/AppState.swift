import AppKit
import KeyboardShortcuts
import Observation
import UniformTypeIdentifiers

extension KeyboardShortcuts.Name {
    static let toggleEnabled = Self("toggleEnabled", initial: .init(.m, modifiers: [.control, .option]))
    static let toggleFreeMode = Self("toggleFreeMode", initial: .init(.p, modifiers: [.control, .option]))

    static let allAppShortcuts: [Self] = [.toggleEnabled, .toggleFreeMode]
}

extension KeyboardShortcuts.Shortcut {
    /// Matches a raw key-down event from `CGEventTap`, ignoring hardware, Caps Lock, numpad and Fn flags
    /// to line up with how `KeyboardShortcuts` registers Carbon hotkeys.
    func matches(keyCode: UInt16, flags: CGEventFlags) -> Bool {
        var pressedModifiers: NSEvent.ModifierFlags = []
        if flags.contains(.maskControl) { pressedModifiers.insert(.control) }
        if flags.contains(.maskAlternate) { pressedModifiers.insert(.option) }
        if flags.contains(.maskShift) { pressedModifiers.insert(.shift) }
        if flags.contains(.maskCommand) { pressedModifiers.insert(.command) }
        return carbonKeyCode == Int(keyCode) && modifiers == pressedModifiers
    }
}

/// App-wide state shared by the menu, the key listener and the synth.
@MainActor
@Observable
public final class AppState {
    private enum Key {
        static let isEnabled = "isEnabled"
        static let soundBankName = "soundBankName"
        static let program = "program"
        static let songName = "songName"
        static let typingMode = "typingMode"
        static let trackID = "trackID"
    }

    /// Plays sounds while typing in other apps. Free mode works either way.
    public var isEnabled: Bool {
        didSet {
            defaults.set(isEnabled, forKey: Key.isEnabled)
            updateKeyListening()
            if !isEnabled { stopAllNotes() }
        }
    }

    public enum ListeningStatus {
        case off, listening, needsPermission, failed
    }

    public private(set) var listeningStatus = ListeningStatus.off

    /// A file in the sounds library, or nil for the macOS built-in sounds.
    var soundBankName: String? {
        didSet {
            defaults.set(soundBankName, forKey: Key.soundBankName)
            loadInstrument()
        }
    }

    /// General MIDI program number (instrument) within the sound bank.
    var program: UInt8 {
        didSet {
            defaults.set(Int(program), forKey: Key.program)
            loadInstrument()
        }
    }

    private(set) var soundBankNames: [String]

    /// The chosen sound bank lacks the chosen program, so the built-in sound plays instead.
    private(set) var isUsingBuiltInFallback = false

    /// A file in the songs library, or nil to play a random melody.
    var songName: String? {
        didSet {
            defaults.set(songName, forKey: Key.songName)
            song = Self.song(named: songName, in: songLibrary)
            trackID = song?.melodyTrackID
        }
    }

    var typingMode: TypingMode {
        didSet {
            defaults.set(typingMode.rawValue, forKey: Key.typingMode)
            updateSteps()
        }
    }

    /// The song track played in `.melody` mode.
    var trackID: Int? {
        didSet {
            defaults.set(trackID, forKey: Key.trackID)
            updateSteps()
        }
    }

    /// While on, a small panel takes keyboard focus and the letter keys play a piano (see `PianoKeyboard`).
    var isFreeModeOn = false {
        didSet {
            guard isFreeModeOn != oldValue else { return }
            stopAllNotes()
            if isFreeModeOn {
                freeModePanel?.show()
            } else {
                freeModePanel?.hide()
            }
        }
    }

    private(set) var piano = PianoKeyboard()

    /// Nil when no song is chosen or its file can't be read.
    private(set) var song: Song?
    private(set) var songNames: [String]

    @ObservationIgnored let soundLibrary: FileLibrary
    @ObservationIgnored let songLibrary: FileLibrary
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let isLive: Bool
    @ObservationIgnored private let keyListener = KeyListener()
    @ObservationIgnored private let synth = Synth()
    @ObservationIgnored private var freeModePanel: FreeModePanel?
    @ObservationIgnored private var startListeningTask: Task<Void, Never>?
    /// Notes started by each key that is still held down, stopped when it is released.
    @ObservationIgnored private var heldNotes: [UInt16: [UInt8]] = [:]
    @ObservationIgnored private var melody = RandomMelody()
    @ObservationIgnored private var steps: [Step] = []
    @ObservationIgnored private var nextStepIndex = 0

    /// - Parameter isLive: false in tests, to skip global hotkeys, key listening and audio.
    public init(
        defaults: UserDefaults = .standard,
        libraryDirectory: URL = .applicationSupportDirectory.appending(path: "Meloki"),
        isLive: Bool = true
    ) {
        self.defaults = defaults
        self.isLive = isLive
        soundLibrary = FileLibrary(
            directory: libraryDirectory.appending(path: "Sounds"),
            fileTypes: [UTType(filenameExtension: "sf2"), UTType(filenameExtension: "dls")].compactMap(\.self)
        )
        let songLibrary = FileLibrary(directory: libraryDirectory.appending(path: "Songs"), fileTypes: [.midi])
        self.songLibrary = songLibrary
        soundBankNames = soundLibrary.fileNames()
        songNames = songLibrary.fileNames()
        isEnabled = defaults.object(forKey: Key.isEnabled) as? Bool ?? true
        soundBankName = defaults.string(forKey: Key.soundBankName)
        let storedProgram = defaults.integer(forKey: Key.program)
        program = (0...127).contains(storedProgram) ? UInt8(storedProgram) : 0
        let storedSongName = defaults.string(forKey: Key.songName)
        songName = storedSongName
        song = Self.song(named: storedSongName, in: songLibrary)
        typingMode = defaults.string(forKey: Key.typingMode).flatMap(TypingMode.init) ?? .melody
        let storedTrackID = defaults.object(forKey: Key.trackID) as? Int
        // The file may have changed since the track was chosen.
        trackID = song?.tracks.contains { $0.id == storedTrackID } == true ? storedTrackID : song?.melodyTrackID
        updateSteps()
        guard isLive else { return }

        KeyboardShortcuts.onKeyUp(for: .toggleEnabled) { [weak self] in
            self?.isEnabled.toggle()
        }
        KeyboardShortcuts.onKeyUp(for: .toggleFreeMode) { [weak self] in
            self?.isFreeModeOn.toggle()
        }
        keyListener.onKeyDown = { [weak self] in self?.keyDown($0, flags: $1) }
        keyListener.onKeyUp = { [weak self] in self?.keyUp($0) }

        let panel = FreeModePanel(content: FreeModeIndicator { [weak self] in self?.piano.octave ?? 0 })
        panel.onKeyDown = { [weak self] in self?.freeModeKeyDown($0) }
        panel.onKeyUp = { [weak self] in self?.keyUp($0) }
        panel.onDismiss = { [weak self] in self?.isFreeModeOn = false }
        freeModePanel = panel
        loadInstrument()
        updateKeyListening()
    }

    public func openInputMonitoringSettings() {
        let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent")!
        NSWorkspace.shared.open(url)
    }

    func addSoundBanks() {
        let added = soundLibrary.addFromOpenPanel()
        soundBankNames = soundLibrary.fileNames()
        if let first = added.first { soundBankName = first }
    }

    func addSongs() {
        let added = songLibrary.addFromOpenPanel()
        songNames = songLibrary.fileNames()
        if let first = added.first { songName = first }
    }

    func restartSong() {
        nextStepIndex = 0
    }

    /// Listens while enabled. Without permission, asks for it and waits until it is granted.
    func updateKeyListening() {
        guard isLive else { return }
        startListeningTask?.cancel()
        guard isEnabled else {
            keyListener.stop()
            listeningStatus = .off
            return
        }
        KeyListener.requestPermission()
        startListeningTask = Task { [weak self] in
            while !Task.isCancelled, let self {
                if KeyListener.hasPermission {
                    listeningStatus = keyListener.start() ? .listening : .failed
                    return
                }
                listeningStatus = .needsPermission
                try? await Task.sleep(for: .seconds(2))
            }
        }
    }

    /// Falls back to the built-in sound when the chosen bank is unreadable or lacks the program.
    private func loadInstrument() {
        guard isLive else { return }
        let soundBank = soundBankName.map(soundLibrary.url(for:)) ?? Synth.builtInSoundBank
        isUsingBuiltInFallback = false
        do {
            try synth.loadInstrument(soundBank: soundBank, program: program)
        } catch where soundBankName != nil {
            isUsingBuiltInFallback = true
            try? synth.loadInstrument(soundBank: Synth.builtInSoundBank, program: program)
        } catch {
            assertionFailure("Built-in sound bank failed to load: \(error)")
        }
    }

    private static func song(named fileName: String?, in library: FileLibrary) -> Song? {
        fileName.flatMap { try? Song(midiFile: library.url(for: $0)) }
    }

    private func updateSteps() {
        stopAllNotes()
        steps = song?.steps(mode: typingMode, trackID: trackID) ?? []
        nextStepIndex = 0
    }

    private func keyDown(_ keyCode: UInt16, flags: CGEventFlags) {
        // In free mode the panel has focus and handles keys itself.
        guard !isFreeModeOn else { return }
        // Global hotkeys fire on key-up, after the listen-only tap already sees key-down.
        guard !isAppShortcut(keyCode: keyCode, flags: flags) else { return }
        keyUp(keyCode)  // In case a key-up was missed.
        guard !steps.isEmpty else {
            return hold([(melody.nextNote(), velocity: 100)], for: keyCode)
        }
        let step = steps[nextStepIndex]
        nextStepIndex = (nextStepIndex + 1) % steps.count
        if typingMode.holdsNotesUntilKeyUp {
            hold(step.map { ($0.key, $0.velocity) }, for: keyCode)
        } else {
            playTimed(step)
        }
    }

    private func isAppShortcut(keyCode: UInt16, flags: CGEventFlags) -> Bool {
        KeyboardShortcuts.Name.allAppShortcuts.contains {
            $0.shortcut?.matches(keyCode: keyCode, flags: flags) == true
        }
    }

    private func freeModeKeyDown(_ keyCode: UInt16) {
        switch keyCode {
        case PianoKeyboard.octaveDownKeyCode:
            piano.shiftOctave(by: -1)
        case PianoKeyboard.octaveUpKeyCode:
            piano.shiftOctave(by: 1)
        default:
            guard let note = piano.note(forKeyCode: keyCode) else { return }
            keyUp(keyCode)
            hold([(note, velocity: 100)], for: keyCode)
        }
    }

    private func hold(_ notes: [(key: UInt8, velocity: UInt8)], for keyCode: UInt16) {
        notes.forEach { synth.noteOn($0.key, velocity: $0.velocity) }
        heldNotes[keyCode] = notes.map(\.key)
    }

    /// Also cancels song notes still scheduled to play.
    private func stopAllNotes() {
        heldNotes.removeAll()
        synth.stop()
    }

    private func playTimed(_ step: Step) {
        for note in step {
            synth.play(note.key, velocity: note.velocity, after: note.delay, for: note.duration)
        }
    }

    private func keyUp(_ keyCode: UInt16) {
        heldNotes.removeValue(forKey: keyCode)?.forEach(synth.noteOff)
    }
}
