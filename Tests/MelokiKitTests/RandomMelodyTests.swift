import Testing
@testable import MelokiKit

struct RandomMelodyTests {
    @Test func staysOnScale() {
        var melody = RandomMelody()
        for _ in 0..<500 {
            #expect(RandomMelody.scale.contains(melody.nextNote()))
        }
    }
}
