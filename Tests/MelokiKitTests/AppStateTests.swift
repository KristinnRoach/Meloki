import CoreGraphics
import Foundation
import KeyboardShortcuts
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
        #expect(state.soundBankName == nil)
        #expect(state.program == 0)
        #expect(state.volume == 100)
        #expect(state.songName == nil)
        #expect(state.stepMode == .melody)
    }

    @Test func settingsPersist() {
        let state = makeState()
        state.isEnabled = false
        state.mode = .free
        state.soundBankName = "Piano.sf2"
        state.program = 12
        state.volume = 40
        state.stepMode = .beat

        let restored = makeState()
        #expect(!restored.isEnabled)
        #expect(restored.mode == .free)
        #expect(restored.soundBankName == "Piano.sf2")
        #expect(restored.program == 12)
        #expect(restored.volume == 40)
        #expect(restored.stepMode == .beat)
    }

    @Test func escapeDisables() {
        let state = makeState()
        state.keyDown(KeyListener.escapeKeyCode, flags: [])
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

    @Test func shortcutMatchingIgnoresNonShortcutEventFlags() {
        let toggleEnabled = KeyboardShortcuts.Shortcut(.m, modifiers: [.control, .option])
        let mKey = UInt16(KeyboardShortcuts.Key.m.rawValue)
        let pKey = UInt16(KeyboardShortcuts.Key.p.rawValue)

        #expect(toggleEnabled.matches(keyCode: mKey, flags: [.maskControl, .maskAlternate]))
        // Real CGEvent flags include non-coalesced, Caps Lock, numpad, and Fn bits.
        #expect(toggleEnabled.matches(
            keyCode: mKey,
            flags: [.maskControl, .maskAlternate, .maskNonCoalesced, .maskAlphaShift, .maskSecondaryFn]
        ))
        #expect(!toggleEnabled.matches(keyCode: mKey, flags: [.maskControl]))
        #expect(!toggleEnabled.matches(keyCode: mKey, flags: [.maskControl, .maskAlternate, .maskShift]))
        #expect(!toggleEnabled.matches(keyCode: pKey, flags: [.maskControl, .maskAlternate]))

        let bareFunctionKey = KeyboardShortcuts.Shortcut(.f12, modifiers: [])
        let f12Key = UInt16(KeyboardShortcuts.Key.f12.rawValue)
        #expect(bareFunctionKey.matches(keyCode: f12Key, flags: [.maskSecondaryFn, .maskNonCoalesced]))
    }
}
