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

    @Test func enabledByDefault() {
        #expect(AppState(defaults: defaults, isLive: false).isEnabled)
    }

    @Test func enabledStatePersists() {
        AppState(defaults: defaults, isLive: false).isEnabled = false
        #expect(!AppState(defaults: defaults, isLive: false).isEnabled)
    }
}
