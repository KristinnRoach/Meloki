import Foundation
import KeyboardInstrumentCore
import SoundCore
import Testing

struct PianoKeyboardTests {
    @Test func defaultsToMajorKeymap() {
        let piano = PianoKeyboard()
        #expect(piano.keymap == .major)
        #expect(piano.note(forKeyCode: 0x06) == 36)  // Z: C2
        #expect(piano.note(forKeyCode: 0x00) == 48)  // A: C3
        #expect(piano.note(forKeyCode: 0x0C) == 60)  // Q: C4
        #expect(piano.note(forKeyCode: 0x12) == 72)  // 1: C5
        #expect(piano.note(forKeyCode: 0x02) == 52)  // D: E3
        #expect(piano.note(forKeyCode: 0x2A) == 67)  // Backslash (ISO home row): G4
        #expect(piano.note(forKeyCode: 0x53) == 60)  // Numpad 1: C4
    }

    @Test func minorAndPentatonicScales() {
        let minor = PianoKeyboard(keymap: .minor)
        #expect(minor.note(forKeyCode: 0x00) == 48)  // A: C3
        #expect(minor.note(forKeyCode: 0x02) == 51)  // D: Eb3
        #expect(minor.note(forKeyCode: 0x04) == 56)  // H: Ab3
        #expect(minor.note(forKeyCode: 0x26) == 58)  // J: Bb3

        let pentatonic = PianoKeyboard(keymap: .pentatonic)
        #expect(pentatonic.note(forKeyCode: 0x00) == 48)  // A: C3
        #expect(pentatonic.note(forKeyCode: 0x03) == 55)  // F: G3
        #expect(pentatonic.note(forKeyCode: 0x05) == 57)  // G: A3
        #expect(pentatonic.note(forKeyCode: 0x04) == 60)  // H: C4
        #expect(pentatonic.note(forKeyCode: 0x18) == 98)  // =: D7
    }

    @Test func chromaticCoversEverySemitoneWithoutGaps() {
        let chromatic = PianoKeyboard(keymap: .chromatic)
        let mainKeys: [UInt16] = [
            0x06, 0x07, 0x08, 0x09, 0x0B, 0x2D, 0x2E, 0x2B, 0x2F, 0x2C,
            0x00, 0x01, 0x02, 0x03, 0x05, 0x04, 0x26, 0x28, 0x25, 0x29, 0x27, 0x2A,
            0x0C, 0x0D, 0x0E, 0x0F, 0x11, 0x10, 0x20, 0x22, 0x1F, 0x23, 0x21, 0x1E,
            0x12, 0x13, 0x14, 0x15, 0x17, 0x16, 0x1A, 0x1C, 0x19, 0x1D, 0x1B, 0x18,
        ]
        let notes = mainKeys.compactMap { chromatic.note(forKeyCode: $0) }
        #expect(notes == Array(UInt8(38)...UInt8(83)))
        #expect(chromatic.note(forKeyCode: 0x00) == 48)  // A: C3
        #expect(chromatic.note(forKeyCode: 0x0C) == 60)  // Q: C4
        #expect(chromatic.note(forKeyCode: 0x12) == 72)  // 1: C5
        #expect(chromatic.note(forKeyCode: 0x53) == 60)  // Numpad 1: C4
        #expect(chromatic.note(forKeyCode: 0x5C) == 68)  // Numpad 9: G#4
    }

    @Test func pianoTwoManualLayout() {
        let piano = PianoKeyboard(keymap: .piano)
        #expect(piano.note(forKeyCode: 0x06) == 48)  // Z: C3
        #expect(piano.note(forKeyCode: 0x01) == 49)  // S: C#3
        #expect(piano.note(forKeyCode: 0x2C) == 64)  // /: E4
        #expect(piano.note(forKeyCode: 0x0C) == 60)  // Q: C4
        #expect(piano.note(forKeyCode: 0x13) == 61)  // 2: C#4
        #expect(piano.note(forKeyCode: 0x21) == 77)  // [: F5
        #expect(piano.note(forKeyCode: 0x18) == 78)  // =: F#5
        #expect(piano.note(forKeyCode: 0x1E) == 79)  // ]: G5
        #expect(piano.note(forKeyCode: 0x00) == nil)  // A: unmapped
        #expect(piano.note(forKeyCode: 0x1B) == nil)  // -: no black key between E5 and F5
        #expect(piano.note(forKeyCode: 0x53) == 60)  // Numpad 1: C4
        #expect(piano.note(forKeyCode: 0x5C) == 74)  // Numpad 9: D5
    }

    @Test func octaveShiftsAreClampedAndOutOfRangeNotesAreNil() {
        var piano = PianoKeyboard(keymap: .pentatonic)
        for _ in 0..<10 { piano.shiftOctave(by: 1) }
        #expect(piano.octave == PianoKeyboard.octaves.upperBound)
        #expect(piano.note(forKeyCode: 0x00) == 84)  // A: C3 + 3 octaves = C6
        #expect(piano.note(forKeyCode: 0x18) == nil)  // =: 98 + 36 = 134 > 127

        for _ in 0..<10 { piano.shiftOctave(by: -1) }
        #expect(piano.octave == PianoKeyboard.octaves.lowerBound)
        #expect(piano.note(forKeyCode: 0x06) == 0)  // Z: 36 - 36 = 0
    }
}

@MainActor
struct KeyboardInstrumentControllerTests {
    private func makeController(defaults: UserDefaults) -> KeyboardInstrumentController {
        let sound = SoundController(
            defaults: defaults,
            soundsDirectory: .temporaryDirectory.appending(path: "KeyboardInstrumentCoreTests-\(UUID().uuidString)"),
            isLive: false
        )
        return KeyboardInstrumentController(defaults: defaults, sound: sound, title: "Test", isLive: false)
    }

    @Test func octaveKeysShiftControllerOctave() {
        let suite = "KeyboardInstrumentCoreTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        let controller = makeController(defaults: defaults)

        controller.handleKeyDown(PianoKeyboard.octaveUpKeyCode)
        #expect(controller.piano.octave == 1)
        controller.handleKeyDown(PianoKeyboard.octaveDownKeyCode)
        controller.handleKeyDown(PianoKeyboard.octaveDownKeyCode)
        #expect(controller.piano.octave == -1)
    }

    @Test func keymapPersistsAndFallsBackToDefaultWhenInvalid() {
        let suite = "KeyboardInstrumentCoreTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!

        let controller = makeController(defaults: defaults)
        #expect(controller.keymap == .major)
        #expect(controller.piano.keymap == .major)

        controller.keymap = .piano
        #expect(controller.piano.keymap == .piano)

        let restored = makeController(defaults: defaults)
        #expect(restored.keymap == .piano)
        #expect(restored.piano.keymap == .piano)

        defaults.set("nonexistent", forKey: "keymap")
        let fallback = makeController(defaults: defaults)
        #expect(fallback.keymap == .default)
        #expect(fallback.piano.keymap == .default)
    }

    @Test func changingKeymapAndHidingOnlyReleaseInstrumentHeldNotes() {
        let suite = "KeyboardInstrumentCoreTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        let sound = SoundController(
            defaults: defaults,
            soundsDirectory: .temporaryDirectory.appending(path: "KeyboardInstrumentCoreTests-\(UUID().uuidString)"),
            isLive: false
        )
        let controller = KeyboardInstrumentController(defaults: defaults, sound: sound, title: "Test", isLive: false)

        controller.handleKeyDown(0x00)  // A in Major -> C3 (48)
        sound.hold([(60, velocity: 100)], for: 0x01)  // Note held outside the instrument

        controller.keymap = .piano
        #expect(sound.heldNotes[0x00] == nil)
        #expect(sound.heldNotes[0x01] == [60])

        controller.handleKeyDown(0x06)  // Z in Piano -> C3 (48)
        #expect(sound.heldNotes[0x06] == [48])
        controller.hide()
        #expect(sound.heldNotes[0x06] == nil)
        #expect(sound.heldNotes[0x01] == [60])
    }
}
