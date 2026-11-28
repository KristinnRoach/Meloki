import Foundation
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
        #expect(state.soundBankName == nil)
        #expect(state.program == 0)
        #expect(state.songName == nil)
        #expect(state.typingMode == .melody)
    }

    @Test func settingsPersist() {
        let state = makeState()
        state.isEnabled = false
        state.soundBankName = "Piano.sf2"
        state.program = 12
        state.typingMode = .beat

        let restored = makeState()
        #expect(!restored.isEnabled)
        #expect(restored.soundBankName == "Piano.sf2")
        #expect(restored.program == 12)
        #expect(restored.typingMode == .beat)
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
