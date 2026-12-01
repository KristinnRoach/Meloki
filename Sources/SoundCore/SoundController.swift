import AppCore
import Foundation
import Observation
import UniformTypeIdentifiers

/// Owns the synth, sound bank library, instrument selection, volume, and key-held notes.
@MainActor
@Observable
public final class SoundController {
    private enum Key {
        static let soundBankName = "soundBankName"
        static let program = "program"
        static let volume = "volume"
    }

    public static let volumeLevels = [100, 80, 60, 40, 20]

    /// A file in the sounds library, or nil for the macOS built-in sounds.
    public var soundBankName: String? {
        didSet {
            defaults.set(soundBankName, forKey: Key.soundBankName)
            loadInstrument()
        }
    }

    /// General MIDI program number (instrument) within the sound bank.
    public var program: UInt8 {
        didSet {
            defaults.set(Int(program), forKey: Key.program)
            loadInstrument()
        }
    }

    /// In percent, one of `volumeLevels`.
    public var volume: Int {
        didSet {
            defaults.set(volume, forKey: Key.volume)
            synth?.volume = Float(volume) / 100
        }
    }

    public private(set) var soundBankNames: [String]

    /// The chosen sound bank lacks the chosen program, so the built-in sound plays instead.
    public private(set) var isUsingBuiltInFallback = false

    @ObservationIgnored public let soundLibrary: FileLibrary
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let synth: Synth?
    /// Notes started by each key that is still held down, stopped when it is released.
    @ObservationIgnored public private(set) var heldNotes: [UInt16: [UInt8]] = [:]

    /// - Parameter isLive: false in tests, to skip loading audio instruments and starting the audio engine.
    public init(
        defaults: UserDefaults = .standard,
        soundsDirectory: URL,
        isLive: Bool = true
    ) {
        self.defaults = defaults
        synth = isLive ? Synth() : nil
        soundLibrary = FileLibrary(
            directory: soundsDirectory,
            fileTypes: [UTType(filenameExtension: "sf2"), UTType(filenameExtension: "dls")].compactMap(\.self)
        )
        soundBankNames = soundLibrary.fileNames()
        soundBankName = defaults.string(forKey: Key.soundBankName)
        let storedProgram = defaults.integer(forKey: Key.program)
        program = (0...127).contains(storedProgram) ? UInt8(storedProgram) : 0
        let storedVolume = defaults.integer(forKey: Key.volume)
        volume = Self.volumeLevels.contains(storedVolume) ? storedVolume : 100
        synth?.volume = Float(volume) / 100
        loadInstrument()
    }

    public func addSoundBanks() {
        let added = soundLibrary.addFromOpenPanel()
        soundBankNames = soundLibrary.fileNames()
        if let first = added.first { soundBankName = first }
    }

    public func hold(_ notes: [(key: UInt8, velocity: UInt8)], for keyCode: UInt16) {
        release(keyCode: keyCode)
        guard !notes.isEmpty else { return }
        if let synth {
            notes.forEach { synth.noteOn($0.key, velocity: $0.velocity) }
        }
        heldNotes[keyCode] = notes.map(\.key)
    }

    public func release(keyCode: UInt16) {
        guard let notes = heldNotes.removeValue(forKey: keyCode), let synth else { return }
        notes.forEach(synth.noteOff)
    }

    public func play(_ note: UInt8, velocity: UInt8, after delay: TimeInterval, for duration: TimeInterval) {
        synth?.play(note, velocity: velocity, after: delay, for: duration)
    }

    /// Silences held notes and cancels any scheduled timed notes.
    public func stopAllNotes() {
        heldNotes.removeAll()
        synth?.stop()
    }

    /// Falls back to the built-in sound when the chosen bank is unreadable or lacks the program.
    private func loadInstrument() {
        guard let synth else { return }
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
}
