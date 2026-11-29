import AudioToolbox
import Foundation
import MIDICore
import Testing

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
        let url = URL.temporaryDirectory.appending(path: "MIDICoreTest-\(UUID().uuidString).mid")
        try Data("not midi".utf8).write(to: url)
        #expect(throws: (any Error).self) { try Song(midiFile: url) }
    }
}

/// Writes a MIDI file at the default 120 BPM: a named melody track, then a lower track with a drum note.
private func makeTestMIDIFile() throws -> URL {
    var newSequence: MusicSequence?
    NewMusicSequence(&newSequence)
    let sequence = try #require(newSequence)
    defer { DisposeMusicSequence(sequence) }

    func addTrack(name: String?, _ notes: [(beat: Double, key: UInt8, channel: UInt8)]) throws {
        var newTrack: MusicTrack?
        MusicSequenceNewTrack(sequence, &newTrack)
        let track = try #require(newTrack)
        if let name { addTrackName(name, to: track) }
        for note in notes {
            var message = MIDINoteMessage(channel: note.channel, note: note.key, velocity: 90, releaseVelocity: 0, duration: 1)
            MusicTrackNewMIDINoteEvent(track, note.beat, &message)
        }
    }
    try addTrack(name: "Lead", [(0, 72, 0), (1, 74, 0)])
    try addTrack(name: nil, [(0, 48, 1), (0, 36, 9)])

    let url = URL.temporaryDirectory.appending(path: "MIDICoreTest-\(UUID().uuidString).mid")
    #expect(MusicSequenceFileCreate(sequence, url as CFURL, .midiType, .eraseFile, 0) == noErr)
    return url
}

/// `MIDIMetaEvent` is variable-length: its text continues past the declared one-byte `data` field.
private func addTrackName(_ name: String, to track: MusicTrack) {
    let text = Array(name.utf8)
    let headerSize = MemoryLayout<MIDIMetaEvent>.offset(of: \.data)!
    let buffer = UnsafeMutableRawPointer.allocate(
        byteCount: max(headerSize + text.count, MemoryLayout<MIDIMetaEvent>.size),
        alignment: MemoryLayout<MIDIMetaEvent>.alignment
    )
    defer { buffer.deallocate() }
    let event = buffer.bindMemory(to: MIDIMetaEvent.self, capacity: 1)
    event.pointee.metaEventType = 0x03
    event.pointee.dataLength = UInt32(text.count)
    text.withUnsafeBytes { (buffer + headerSize).copyMemory(from: $0.baseAddress!, byteCount: text.count) }
    MusicTrackNewMetaEvent(track, 0, event)
}
