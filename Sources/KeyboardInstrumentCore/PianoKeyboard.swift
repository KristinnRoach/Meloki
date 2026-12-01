/// Translates physical key presses into MIDI notes using a `Keymap` and octave offset.
/// Down and Up arrows shift the octave.
public struct PianoKeyboard: Sendable {
    public static let octaveDownKeyCode: UInt16 = 0x7D
    public static let octaveUpKeyCode: UInt16 = 0x7E
    public static let octaves = -3...3

    public var keymap: Keymap

    /// Octaves above or below the keymap's default pitch.
    public private(set) var octave = 0

    public init(keymap: Keymap = .default) {
        self.keymap = keymap
    }

    public func note(forKeyCode keyCode: UInt16) -> UInt8? {
        guard let base = keymap.baseNote(forKeyCode: keyCode) else { return nil }
        let shifted = base + octave * 12
        return (0...127).contains(shifted) ? UInt8(shifted) : nil
    }

    public mutating func shiftOctave(by offset: Int) {
        octave = min(max(octave + offset, Self.octaves.lowerBound), Self.octaves.upperBound)
    }
}
