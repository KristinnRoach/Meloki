import AppCore
import CoreGraphics
import Foundation
import KeyboardInstrumentCore
import KeyboardShortcuts
import KeyListenerCore
import MIDICore
import Observation
import SoundCore
import UniformTypeIdentifiers

extension KeyboardShortcuts.Name {
    static let toggleEnabled = Self("toggleEnabled", initial: .init(.m, modifiers: [.control, .option]))
}

/// App-wide state shared by the menu, the key monitor, the keyboard instrument, and the synth.
@MainActor
@Observable
public final class AppState {
    private enum Key {
        static let isEnabled = "isEnabled"
        static let mode = "mode"
        static let songName = "songName"
        static let stepMode = "stepMode"
        static let trackID = "trackID"
    }

    /// Turns the current mode on or off. Esc turns it off.
    public var isEnabled: Bool {
        didSet {
            guard isEnabled != oldValue else { return }
            defaults.set(isEnabled, forKey: Key.isEnabled)
            updateMode()
        }
    }

    /// Remembered across launches. Free mode always starts off, since it takes keyboard focus.
    var mode: Mode {
        didSet {
            guard mode != oldValue else { return }
            defaults.set(mode.rawValue, forKey: Key.mode)
            updateMode()
        }
    }

    /// A file in the songs library, or nil when none is chosen (song mode is silent then).
    var songName: String? {
        didSet {
            defaults.set(songName, forKey: Key.songName)
            song = Self.song(named: songName, in: songLibrary)
            trackID = song?.melodyTrackID
        }
    }

    var stepMode: StepMode {
        didSet {
            defaults.set(stepMode.rawValue, forKey: Key.stepMode)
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

    /// Nil when no song is chosen or its file can't be read.
    private(set) var song: Song?
    private(set) var songNames: [String]

    public let sound: SoundController
    public let instrument: KeyboardInstrumentController
    public let keyMonitor: GlobalKeyMonitor

    @ObservationIgnored let songLibrary: FileLibrary
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let isLive: Bool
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
        let sound = SoundController(
            defaults: defaults,
            soundsDirectory: libraryDirectory.appending(path: "Sounds"),
            isLive: isLive
        )
        self.sound = sound
        let instrument = KeyboardInstrumentController(defaults: defaults, sound: sound, title: "Free Mode", isLive: isLive)
        self.instrument = instrument
        let keyMonitor = GlobalKeyMonitor(isLive: isLive)
        self.keyMonitor = keyMonitor

        let songLibrary = FileLibrary(directory: libraryDirectory.appending(path: "Songs"), fileTypes: [.midi])
        self.songLibrary = songLibrary
        songNames = songLibrary.fileNames()
        // Generative by default: it plays something before any song is imported.
        let mode = defaults.string(forKey: Key.mode).flatMap(Mode.init) ?? .generative
        self.mode = mode
        let isEnabled = mode != .free && defaults.object(forKey: Key.isEnabled) as? Bool ?? true
        self.isEnabled = isEnabled
        // Saves the forced off in free mode, so switching to another mode later doesn't restore an old on.
        defaults.set(isEnabled, forKey: Key.isEnabled)
        let storedSongName = defaults.string(forKey: Key.songName)
        songName = storedSongName
        song = Self.song(named: storedSongName, in: songLibrary)
        stepMode = defaults.string(forKey: Key.stepMode).flatMap(StepMode.init) ?? .melody
        let storedTrackID = defaults.object(forKey: Key.trackID) as? Int
        // The file may have changed since the track was chosen.
        trackID = song?.tracks.contains { $0.id == storedTrackID } == true ? storedTrackID : song?.melodyTrackID
        updateSteps()
        guard isLive else { return }

        KeyboardShortcuts.onKeyUp(for: .toggleEnabled) { [weak self] in
            self?.isEnabled.toggle()
        }
        keyMonitor.onKeyDown = { [weak self] in self?.keyDown($0, flags: $1) }
        keyMonitor.onKeyUp = { [weak self] in self?.sound.release(keyCode: $0) }
        instrument.onDismiss = { [weak self] in self?.isEnabled = false }
        updateKeyListening()
    }

    func addSongs() {
        let added = songLibrary.addFromOpenPanel()
        songNames = songLibrary.fileNames()
        if let first = added.first { songName = first }
    }

    func restartSong() {
        nextStepIndex = 0
    }

    /// Starts or stops key listening and the free mode panel to match `isEnabled` and `mode`.
    private func updateMode() {
        sound.stopAllNotes()
        updateKeyListening()
        if isEnabled && mode == .free {
            instrument.show()
        } else {
            instrument.hide()
        }
    }

    /// Listens while song or generative mode is on.
    func updateKeyListening() {
        guard isLive else { return }
        if isEnabled && mode != .free {
            keyMonitor.start()
        } else {
            keyMonitor.stop()
        }
    }

    private static func song(named fileName: String?, in library: FileLibrary) -> Song? {
        fileName.flatMap { try? Song(midiFile: library.url(for: $0)) }
    }

    private func updateSteps() {
        sound.stopAllNotes()
        steps = song?.steps(mode: stepMode, trackID: trackID) ?? []
        nextStepIndex = 0
    }

    func keyDown(_ keyCode: UInt16, flags: CGEventFlags) {
        // Global hotkeys fire on key-up, after the listen-only tap already sees key-down.
        guard !isAppShortcut(keyCode: keyCode, flags: flags) else { return }
        guard keyCode != KeyCode.escape else {
            isEnabled = false
            return
        }
        switch mode {
        case .song:
            playNextStep(for: keyCode)
        case .generative:
            sound.hold([(melody.nextNote(), velocity: 100)], for: keyCode)
        case .free:
            break  // The free mode panel handles keys itself.
        }
    }

    private func playNextStep(for keyCode: UInt16) {
        guard !steps.isEmpty else { return }
        let step = steps[nextStepIndex]
        nextStepIndex = (nextStepIndex + 1) % steps.count
        if stepMode.holdsNotesUntilKeyUp {
            sound.hold(step.map { ($0.key, $0.velocity) }, for: keyCode)
        } else {
            playTimed(step)
        }
    }

    private func isAppShortcut(keyCode: UInt16, flags: CGEventFlags) -> Bool {
        KeyboardShortcuts.Name.toggleEnabled.shortcut?.matches(keyCode: keyCode, flags: flags) == true
    }

    private func playTimed(_ step: Step) {
        for note in step {
            sound.play(note.key, velocity: note.velocity, after: note.delay, for: note.duration)
        }
    }
}
