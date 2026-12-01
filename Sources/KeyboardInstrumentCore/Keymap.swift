/// Preset keyboard-to-MIDI note layouts using physical macOS virtual key codes,
/// so keys stay in the same musical positions regardless of input language.
public enum Keymap: String, CaseIterable, Identifiable, Sendable {
    case major
    case minor
    case pentatonic
    case chromatic
    case piano

    public static let `default`: Self = .major

    public var id: Self { self }

    public var title: String {
        switch self {
        case .major: "Major"
        case .minor: "Minor"
        case .pentatonic: "Pentatonic"
        case .chromatic: "Chromatic"
        case .piano: "Piano"
        }
    }

    /// MIDI note number at octave 0 for the given physical key code, or nil if unmapped.
    public func baseNote(forKeyCode keyCode: UInt16) -> Int? {
        notes[keyCode]
    }

    private var notes: [UInt16: Int] {
        switch self {
        case .major: Self.majorNotes
        case .minor: Self.minorNotes
        case .pentatonic: Self.pentatonicNotes
        case .chromatic: Self.chromaticNotes
        case .piano: Self.pianoNotes
        }
    }

    /// Physical macOS virtual key codes (from Carbon HIToolbox `Events.h`).
    private enum Key {
        static let a: UInt16 = 0x00
        static let s: UInt16 = 0x01
        static let d: UInt16 = 0x02
        static let f: UInt16 = 0x03
        static let h: UInt16 = 0x04
        static let g: UInt16 = 0x05
        static let z: UInt16 = 0x06
        static let x: UInt16 = 0x07
        static let c: UInt16 = 0x08
        static let v: UInt16 = 0x09
        static let b: UInt16 = 0x0B
        static let q: UInt16 = 0x0C
        static let w: UInt16 = 0x0D
        static let e: UInt16 = 0x0E
        static let r: UInt16 = 0x0F
        static let y: UInt16 = 0x10
        static let t: UInt16 = 0x11
        static let digit1: UInt16 = 0x12
        static let digit2: UInt16 = 0x13
        static let digit3: UInt16 = 0x14
        static let digit4: UInt16 = 0x15
        static let digit6: UInt16 = 0x16
        static let digit5: UInt16 = 0x17
        static let equal: UInt16 = 0x18
        static let digit9: UInt16 = 0x19
        static let digit7: UInt16 = 0x1A
        static let minus: UInt16 = 0x1B
        static let digit8: UInt16 = 0x1C
        static let digit0: UInt16 = 0x1D
        static let rightBracket: UInt16 = 0x1E
        static let o: UInt16 = 0x1F
        static let u: UInt16 = 0x20
        static let leftBracket: UInt16 = 0x21
        static let i: UInt16 = 0x22
        static let p: UInt16 = 0x23
        static let l: UInt16 = 0x25
        static let j: UInt16 = 0x26
        static let quote: UInt16 = 0x27
        static let k: UInt16 = 0x28
        static let semicolon: UInt16 = 0x29
        static let backslash: UInt16 = 0x2A
        static let comma: UInt16 = 0x2B
        static let slash: UInt16 = 0x2C
        static let n: UInt16 = 0x2D
        static let m: UInt16 = 0x2E
        static let period: UInt16 = 0x2F

        static let keypad1: UInt16 = 0x53
        static let keypad2: UInt16 = 0x54
        static let keypad3: UInt16 = 0x55
        static let keypad4: UInt16 = 0x56
        static let keypad5: UInt16 = 0x57
        static let keypad6: UInt16 = 0x58
        static let keypad7: UInt16 = 0x59
        static let keypad8: UInt16 = 0x5B
        static let keypad9: UInt16 = 0x5C
    }

    /// Four main rows bottom-to-top. Backslash sits at the end of the home row (ISO layout).
    private static let rows: [[UInt16]] = [
        [Key.z, Key.x, Key.c, Key.v, Key.b, Key.n, Key.m, Key.comma, Key.period, Key.slash],
        [Key.a, Key.s, Key.d, Key.f, Key.g, Key.h, Key.j, Key.k, Key.l, Key.semicolon, Key.quote, Key.backslash],
        [Key.q, Key.w, Key.e, Key.r, Key.t, Key.y, Key.u, Key.i, Key.o, Key.p, Key.leftBracket, Key.rightBracket],
        [Key.digit1, Key.digit2, Key.digit3, Key.digit4, Key.digit5, Key.digit6, Key.digit7, Key.digit8, Key.digit9, Key.digit0, Key.minus, Key.equal],
    ]

    private static let numpad: [UInt16] = [
        Key.keypad1, Key.keypad2, Key.keypad3,
        Key.keypad4, Key.keypad5, Key.keypad6,
        Key.keypad7, Key.keypad8, Key.keypad9,
    ]

    private static let middleC = 60

    private static let majorNotes = scaleNotes(baseNote: 36, scale: [0, 2, 4, 5, 7, 9, 11])
    private static let minorNotes = scaleNotes(baseNote: 36, scale: [0, 2, 3, 5, 7, 8, 10])
    private static let pentatonicNotes = scaleNotes(baseNote: 36, scale: [0, 2, 4, 7, 9])
    private static let chromaticNotes = makeChromaticNotes()

    /// Two-manual piano layout: lower manual on Z/A rows (C3–E4), upper manual on Q/1 rows (C4–G5).
    private static let pianoNotes: [UInt16: Int] = [
        Key.z: 48, Key.s: 49, Key.x: 50, Key.d: 51, Key.c: 52, Key.v: 53, Key.g: 54,
        Key.b: 55, Key.h: 56, Key.n: 57, Key.j: 58, Key.m: 59, Key.comma: 60, Key.l: 61,
        Key.period: 62, Key.semicolon: 63, Key.slash: 64,

        Key.q: 60, Key.digit2: 61, Key.w: 62, Key.digit3: 63, Key.e: 64, Key.r: 65,
        Key.digit5: 66, Key.t: 67, Key.digit6: 68, Key.y: 69, Key.digit7: 70, Key.u: 71,
        Key.i: 72, Key.digit9: 73, Key.o: 74, Key.digit0: 75, Key.p: 76, Key.leftBracket: 77,
        Key.equal: 78, Key.rightBracket: 79,

        Key.keypad1: 60, Key.keypad2: 62, Key.keypad3: 64,
        Key.keypad4: 65, Key.keypad5: 67, Key.keypad6: 69,
        Key.keypad7: 71, Key.keypad8: 72, Key.keypad9: 74,
    ]

    /// Maps each row one octave above the previous using the given scale intervals, plus C4 on the numpad.
    private static func scaleNotes(baseNote: Int, scale: [Int]) -> [UInt16: Int] {
        var map: [UInt16: Int] = [:]
        for (rowIndex, row) in rows.enumerated() {
            let rowBase = baseNote + rowIndex * 12
            for (keyIndex, keyCode) in row.enumerated() {
                map[keyCode] = rowBase + (keyIndex / scale.count) * 12 + scale[keyIndex % scale.count]
            }
        }
        for (keyIndex, keyCode) in numpad.enumerated() {
            map[keyCode] = middleC + (keyIndex / scale.count) * 12 + scale[keyIndex % scale.count]
        }
        return map
    }

    /// Contiguous chromatic layout: A/Q/1 rows each cover a full C-to-B octave (C3/C4/C5),
    /// and the 10-key Z row leads directly into A (D2–B2) with no missing semitones.
    /// Assumes ISO physical rows where `Backslash` (B3) sits at the end of the home row;
    /// on ANSI keyboards that key sits above Return.
    private static func makeChromaticNotes() -> [UInt16: Int] {
        var map: [UInt16: Int] = [:]
        let bottomRowStart = 48 - rows[0].count
        for (keyIndex, keyCode) in rows[0].enumerated() {
            map[keyCode] = bottomRowStart + keyIndex
        }
        for rowIndex in 1..<rows.count {
            let rowBase = 48 + (rowIndex - 1) * 12
            for (keyIndex, keyCode) in rows[rowIndex].enumerated() {
                map[keyCode] = rowBase + keyIndex
            }
        }
        for (keyIndex, keyCode) in numpad.enumerated() {
            map[keyCode] = middleC + keyIndex
        }
        return map
    }
}
