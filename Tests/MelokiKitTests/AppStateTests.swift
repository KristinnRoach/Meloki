import AppCore
import CoreGraphics
import Foundation
import KeyboardInstrumentCore
import MIDICore
import Testing
@testable import MelokiKit

// Serialized: tests share one defaults suite.
@MainActor
@Suite(.serialized)
struct AppStateTests {
    let defaults: UserDefaults

    init() {
        let suite = "MelokiKitTests.AppState"
        UserDefaults().removePersistentDomain(forName: suite)
        defaults = UserDefaults(suiteName: suite)!
    }

    private let libraryDirectory = URL.temporaryDirectory.appending(path: "MelokiTests-\(UUID().uuidString)")

    private func makeState() -> AppState {
        AppState(defaults: defaults, libraryDirectory: libraryDirectory, isLive: false)
    }

    @Test func defaultSettings() {
        let state = makeState()
        #expect(state.isEnabled)
        #expect(state.mode == .generative)
        #expect(state.instrument.keymap == .major)
        #expect(state.sound.soundBankName == nil)
        #expect(state.sound.program == 0)
        #expect(state.sound.volume == 100)
        #expect(state.songName == nil)
        #expect(state.stepMode == .melody)
    }

    @Test func settingsPersist() {
        let state = makeState()
        state.isEnabled = false
        state.mode = .free
        state.instrument.keymap = .pentatonic
        state.sound.soundBankName = "Piano.sf2"
        state.sound.program = 12
        state.sound.volume = 40
        state.stepMode = .beat

        let restored = makeState()
        #expect(!restored.isEnabled)
        #expect(restored.mode == .free)
        #expect(restored.instrument.keymap == .pentatonic)
        #expect(restored.sound.soundBankName == "Piano.sf2")
        #expect(restored.sound.program == 12)
        #expect(restored.sound.volume == 40)
        #expect(restored.stepMode == .beat)
    }

    @Test func escapeDisables() {
        let state = makeState()
        state.keyDown(KeyCode.escape, flags: [])
        #expect(!state.isEnabled)
    }

    @Test func freeModeStartsOff() {
        let state = makeState()
        state.mode = .free
        state.isEnabled = true

        let relaunched = makeState()
        #expect(!relaunched.isEnabled)
        relaunched.mode = .song
        #expect(!makeState().isEnabled)
    }

    @Test func staleTrackFallsBackToMelodyTrack() throws {
        let songName = try makeState().songLibrary.add(makeTestMIDIFile())
        defaults.set(songName, forKey: "songName")
        defaults.set(99, forKey: "trackID")

        let state = makeState()
        #expect(state.song != nil)
        #expect(state.trackID == state.song?.melodyTrackID)
    }
}
