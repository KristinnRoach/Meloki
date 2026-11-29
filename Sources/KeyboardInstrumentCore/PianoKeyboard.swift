/// Piano key layout on a computer keyboard: the middle letter row plays white keys from C (A S D F G H J K L ; '),
/// the row above plays the black keys between them (W E · T Y U · O P), Z and X shift the octave.
/// Uses physical key positions, so it works with any keyboard layout.
public struct PianoKeyboard: Sendable {
    public static let octaveDownKeyCode: UInt16 = 6
    public static let octaveUpKeyCode: UInt16 = 7
    public static let octaves = -3...3

    /// Semitones above C, by macOS virtual key code.
    private static let semitones: [UInt16: Int] = [
        0: 0, 13: 1, 1: 2, 14: 3, 2: 4, 3: 5, 17: 6, 5: 7, 16: 8, 4: 9, 32: 10, 38: 11,
        40: 12, 31: 13, 37: 14, 35: 15, 41: 16, 39: 17,
    ]
    private static let middleC = 60

    /// Octaves above or below middle C.
    public private(set) var octave = 0

    public init() {}

    public func note(forKeyCode keyCode: UInt16) -> UInt8? {
        Self.semitones[keyCode].map { UInt8(Self.middleC + octave * 12 + $0) }
    }

    public mutating func shiftOctave(by offset: Int) {
        octave = min(max(octave + offset, Self.octaves.lowerBound), Self.octaves.upperBound)
    }
}
