import Foundation
import KeyboardInstrumentCore
import Testing
@testable import QuickKeyzKit

// Serialized: tests share one defaults suite.
@MainActor
@Suite(.serialized)
struct QuickKeyzStateTests {
    let defaults: UserDefaults

    init() {
        let suite = "QuickKeyzKitTests.QuickKeyzState"
        UserDefaults().removePersistentDomain(forName: suite)
        defaults = UserDefaults(suiteName: suite)!
    }

    private let libraryDirectory = URL.temporaryDirectory.appending(path: "QuickKeyzTests-\(UUID().uuidString)")

    private func makeState() -> QuickKeyzState {
        QuickKeyzState(defaults: defaults, libraryDirectory: libraryDirectory, isLive: false)
    }

    @Test func startsOffWithDefaultSoundSettings() {
        let state = makeState()
        #expect(!state.isEnabled)
        #expect(state.instrument.keymap == .major)
        #expect(state.sound.soundBankName == nil)
        #expect(state.sound.program == 0)
        #expect(state.sound.volume == 100)
    }

    @Test func soundSettingsPersistButStartsOffOnRelaunch() {
        let state = makeState()
        state.isEnabled = true
        state.instrument.keymap = .minor
        state.sound.soundBankName = "Piano.sf2"
        state.sound.program = 4
        state.sound.volume = 60

        let relaunched = makeState()
        #expect(!relaunched.isEnabled)
        #expect(relaunched.instrument.keymap == .minor)
        #expect(relaunched.sound.soundBankName == "Piano.sf2")
        #expect(relaunched.sound.program == 4)
        #expect(relaunched.sound.volume == 60)
    }

    @Test func octaveKeysUpdateInstrument() {
        let state = makeState()
        state.instrument.handleKeyDown(PianoKeyboard.octaveUpKeyCode)
        #expect(state.instrument.piano.octave == 1)
    }
}
