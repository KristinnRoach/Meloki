import MIDICore
import Testing
@testable import MelokiKit

struct StepModeTests {
    private func note(_ key: UInt8, beat: Double) -> Song.Note {
        Song.Note(key: key, velocity: 100, beat: beat, time: beat / 2, duration: 0.25)
    }

    private var song: Song {
        Song(tracks: [
            .init(id: 0, name: "Melody", notes: [note(72, beat: 0), note(76, beat: 0), note(74, beat: 0.5)]),
            .init(id: 1, name: "Bass", notes: [note(48, beat: 0), note(72, beat: 0.01), note(50, beat: 1)]),
        ])
    }

    private func keys(_ steps: [Step]) -> [[UInt8]] {
        steps.map { $0.map(\.key) }
    }

    @Test func melodyStepsThroughChordsOfOneTrack() {
        #expect(keys(song.steps(mode: .melody, trackID: 0)) == [[72, 76], [74]])
        #expect(keys(song.steps(mode: .melody, trackID: nil)) == [])
    }

    @Test func allTracksMergesOnsetsAndDropsRepeatedKeys() {
        #expect(keys(song.steps(mode: .allTracks, trackID: nil)) == [[72, 76, 48], [74], [50]])
    }

    @Test func beatKeepsRhythmFromFirstNote() {
        let steps = song.steps(mode: .beat, trackID: nil)
        #expect(keys(steps) == [[72, 76, 48, 72, 74], [50]])
        #expect(steps[0].map(\.delay) == [0, 0, 0, 0.005, 0.25])
    }
}
