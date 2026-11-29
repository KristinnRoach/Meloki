import AVFoundation
import os

/// Plays notes through a sampler instrument loaded from a sound bank (.dls or .sf2).
@MainActor
public final class Synth {
    public static let builtInSoundBank = URL(
        filePath: "/System/Library/Components/CoreAudio.component/Contents/Resources/gs_instruments.dls"
    )

    private let engine = AVAudioEngine()
    private let sampler = AVAudioUnitSampler()
    private let log = Logger(subsystem: Bundle.main.bundleIdentifier ?? "SoundCore", category: "Synth")
    /// How many callers hold each note: it starts with the first and stops with the last,
    /// so releasing one of two keys that play the same note doesn't cut it off.
    private var holdCounts: [UInt8: Int] = [:]
    /// The latest timed note on each pitch; only it may end that pitch.
    private var timedNoteIDs: [UInt8: Int] = [:]
    private var nextTimedNoteID = 0
    /// Changes on `stop()`, so timed notes scheduled before it never sound.
    private var session = 0

    public init() {
        engine.attach(sampler)
        engine.connect(sampler, to: engine.mainMixerNode, format: nil)
    }

    /// 0 is silent, 1 is full volume.
    public var volume: Float {
        get { engine.mainMixerNode.outputVolume }
        set { engine.mainMixerNode.outputVolume = newValue }
    }

    public func loadInstrument(soundBank: URL, program: UInt8) throws {
        try sampler.loadSoundBankInstrument(
            at: soundBank,
            program: program,
            bankMSB: UInt8(kAUSampler_DefaultMelodicBankMSB),
            bankLSB: UInt8(kAUSampler_DefaultBankLSB)
        )
    }

    public func noteOn(_ note: UInt8, velocity: UInt8 = 100) {
        holdCounts[note, default: 0] += 1
        if holdCounts[note] == 1 { start(note, velocity: velocity) }
    }

    public func noteOff(_ note: UInt8) {
        guard let count = holdCounts[note] else { return }
        if count > 1 {
            holdCounts[note] = count - 1
        } else {
            holdCounts[note] = nil
            sampler.stopNote(note, onChannel: 0)
        }
    }

    /// Plays a note for a fixed time. A newer timed note on the same pitch restarts it
    /// and takes it over, so the older note's end doesn't cut the newer one short.
    public func play(_ note: UInt8, velocity: UInt8, after delay: TimeInterval, for duration: TimeInterval) {
        let session = session
        Task {
            try? await Task.sleep(for: .seconds(delay))
            guard session == self.session else { return }
            nextTimedNoteID += 1
            let id = nextTimedNoteID
            if timedNoteIDs[note] != nil { sampler.stopNote(note, onChannel: 0) }
            timedNoteIDs[note] = id
            start(note, velocity: velocity)

            try? await Task.sleep(for: .seconds(duration))
            guard session == self.session, timedNoteIDs[note] == id else { return }
            timedNoteIDs[note] = nil
            sampler.stopNote(note, onChannel: 0)
        }
    }

    /// Silences everything, cancels scheduled notes and releases the audio hardware until the next note.
    public func stop() {
        session += 1
        holdCounts.removeAll()
        timedNoteIDs.removeAll()
        engine.pause()
        engine.reset()
    }

    private func start(_ note: UInt8, velocity: UInt8) {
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
}
