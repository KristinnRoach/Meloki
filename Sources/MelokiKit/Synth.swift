import AVFoundation
import os

/// Plays notes through a sampler instrument loaded from a sound bank (.dls or .sf2).
@MainActor
final class Synth {
    static let builtInSoundBank = URL(
        filePath: "/System/Library/Components/CoreAudio.component/Contents/Resources/gs_instruments.dls"
    )

    private let engine = AVAudioEngine()
    private let sampler = AVAudioUnitSampler()
    private let log = Logger(subsystem: "app.meloki.Meloki", category: "Synth")
    /// How many callers hold each note: it starts with the first and stops with the last,
    /// so releasing one of two keys that play the same note doesn't cut it off.
    private var holdCounts: [UInt8: Int] = [:]

    init() {
        engine.attach(sampler)
        engine.connect(sampler, to: engine.mainMixerNode, format: nil)
    }

    func loadInstrument(soundBank: URL, program: UInt8) throws {
        try sampler.loadSoundBankInstrument(
            at: soundBank,
            program: program,
            bankMSB: UInt8(kAUSampler_DefaultMelodicBankMSB),
            bankLSB: UInt8(kAUSampler_DefaultBankLSB)
        )
    }

    func noteOn(_ note: UInt8, velocity: UInt8 = 100) {
        holdCounts[note, default: 0] += 1
        guard holdCounts[note] == 1 else { return }
        // Started lazily: the engine also stops by itself when the output device changes.
        if !engine.isRunning {
            do {
                try engine.start()
            } catch {
                log.error("Audio engine failed to start: \(error)")
                return
            }
        }
        sampler.startNote(note, withVelocity: velocity, onChannel: 0)
    }

    func noteOff(_ note: UInt8) {
        guard let count = holdCounts[note] else { return }
        if count > 1 {
            holdCounts[note] = count - 1
        } else {
            holdCounts[note] = nil
            sampler.stopNote(note, onChannel: 0)
        }
    }

    /// Silences everything and releases the audio hardware while Meloki is off.
    func stop() {
        holdCounts.removeAll()
        engine.pause()
        engine.reset()
    }
}
