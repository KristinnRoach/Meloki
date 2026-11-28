import Testing
@testable import MelokiKit

struct GeneralMIDITests {
    @Test func coversAllPrograms() {
        #expect(GeneralMIDI.families.flatMap(\.programs) == Array(0...127))
        #expect(GeneralMIDI.instrumentName(program: 0) == "Acoustic Grand Piano")
        #expect(GeneralMIDI.instrumentName(program: 127) == "Gunshot")
    }
}
