import AppKit
import KeyboardShortcuts
import Observation
import UniformTypeIdentifiers

extension KeyboardShortcuts.Name {
    static let toggleEnabled = Self("toggleEnabled", initial: .init(.m, modifiers: [.control, .option]))
}

/// App-wide state shared by the menu, the key listener and the synth.
@MainActor
@Observable
public final class AppState {
    private enum Key {
        static let isEnabled = "isEnabled"
        static let soundBankName = "soundBankName"
        static let program = "program"
    }

    /// Master switch: when off, key presses play nothing.
    public var isEnabled: Bool {
        didSet {
            defaults.set(isEnabled, forKey: Key.isEnabled)
            updateKeyListening()
            if !isEnabled {
                heldNotes.removeAll()
                synth.stop()
            }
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

    @ObservationIgnored let soundLibrary: FileLibrary
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let isLive: Bool
    @ObservationIgnored private let keyListener = KeyListener()
    @ObservationIgnored private let synth = Synth()
    @ObservationIgnored private var startListeningTask: Task<Void, Never>?
    /// Notes started by each key that is still held down, stopped when it is released.
    @ObservationIgnored private var heldNotes: [UInt16: [UInt8]] = [:]
    @ObservationIgnored private var melody = RandomMelody()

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
        soundBankNames = soundLibrary.fileNames()
        isEnabled = defaults.object(forKey: Key.isEnabled) as? Bool ?? true
        soundBankName = defaults.string(forKey: Key.soundBankName)
        let storedProgram = defaults.integer(forKey: Key.program)
        program = (0...127).contains(storedProgram) ? UInt8(storedProgram) : 0
        guard isLive else { return }

        KeyboardShortcuts.onKeyUp(for: .toggleEnabled) { [weak self] in
            self?.isEnabled.toggle()
        }
        keyListener.onKeyDown = { [weak self] in self?.keyDown($0) }
        keyListener.onKeyUp = { [weak self] in self?.keyUp($0) }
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

    private func keyDown(_ keyCode: UInt16) {
        let notes = [melody.nextNote()]
        notes.forEach { synth.noteOn($0) }
        heldNotes[keyCode] = notes
    }

    private func keyUp(_ keyCode: UInt16) {
        heldNotes.removeValue(forKey: keyCode)?.forEach(synth.noteOff)
    }
}
