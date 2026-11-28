/// Played when no song is loaded: a random walk over two octaves of the C major pentatonic scale,
/// which sounds pleasant in any order.
struct RandomMelody {
    static let scale: [UInt8] = [60, 62, 64, 67, 69, 72, 74, 76, 79, 81]

    private var index = 0

    mutating func nextNote() -> UInt8 {
        index = min(max(index + Int.random(in: -2...2), 0), Self.scale.count - 1)
        return Self.scale[index]
    }
}
