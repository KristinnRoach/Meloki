import Foundation
import Testing
@testable import MelokiKit

struct SongTests {
    @Test func parsesNotesPerTrackWithoutDrums() throws {
        let song = try Song(midiFile: makeTestMIDIFile())

        #expect(song.tracks.map(\.name) == ["Lead", "Track 2"])
        #expect(song.tracks[0].notes.map(\.key) == [72, 74])
        #expect(song.tracks[1].notes.map(\.key) == [48])
        #expect(song.tracks[0].notes[1].time == 0.5)
        #expect(song.tracks[0].notes[1].duration == 0.5)
        #expect(song.melodyTrackID == song.tracks[0].id)
    }

    @Test func rejectsNonMIDIFile() throws {
        let url = URL.temporaryDirectory.appending(path: "MelokiTest-\(UUID().uuidString).mid")
        try Data("not midi".utf8).write(to: url)
        #expect(throws: (any Error).self) { try Song(midiFile: url) }
    }
}
