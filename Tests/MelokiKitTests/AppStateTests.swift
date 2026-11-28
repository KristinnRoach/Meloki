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

    private func makeState() -> AppState {
        AppState(defaults: defaults, libraryDirectory: .temporaryDirectory.appending(path: "MelokiTests"), isLive: false)
    }

    @Test func defaultSettings() {
        let state = makeState()
        #expect(state.isEnabled)
        #expect(state.soundBankName == nil)
        #expect(state.program == 0)
    }

    @Test func settingsPersist() {
        let state = makeState()
        state.isEnabled = false
        state.soundBankName = "Piano.sf2"
        state.program = 12

        let restored = makeState()
        #expect(!restored.isEnabled)
        #expect(restored.soundBankName == "Piano.sf2")
        #expect(restored.program == 12)
    }
}
