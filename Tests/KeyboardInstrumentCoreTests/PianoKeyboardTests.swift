import Foundation
import KeyboardInstrumentCore
import SoundCore
import Testing

struct PianoKeyboardTests {
    @Test func mapsLetterRowsToPianoKeys() {
        let piano = PianoKeyboard()
        #expect(piano.note(forKeyCode: 0) == 60)  // A: middle C
        #expect(piano.note(forKeyCode: 13) == 61)  // W: C#
        #expect(piano.note(forKeyCode: 39) == 77)  // ': F above the next C
        #expect(piano.note(forKeyCode: 15) == nil)  // R: no black key between E and F
    }

    @Test func octaveShiftsAreClamped() {
        var piano = PianoKeyboard()
        for _ in 0..<10 { piano.shiftOctave(by: 1) }
        #expect(piano.octave == PianoKeyboard.octaves.upperBound)
        #expect(piano.note(forKeyCode: 0) == 96)
    }
}

@MainActor
struct KeyboardInstrumentControllerTests {
    @Test func octaveKeysShiftControllerOctave() {
        let suite = "KeyboardInstrumentCoreTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        let sound = SoundController(
            defaults: defaults,
            soundsDirectory: .temporaryDirectory.appending(path: "KeyboardInstrumentCoreTests-\(UUID().uuidString)"),
            isLive: false
        )
        let controller = KeyboardInstrumentController(sound: sound, title: "Test", isLive: false)

        controller.handleKeyDown(PianoKeyboard.octaveUpKeyCode)
        #expect(controller.piano.octave == 1)
        controller.handleKeyDown(PianoKeyboard.octaveDownKeyCode)
        controller.handleKeyDown(PianoKeyboard.octaveDownKeyCode)
        #expect(controller.piano.octave == -1)
    }
}
