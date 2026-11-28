import AudioToolbox
import Foundation

/// The notes of a MIDI file, per track.
/// Drum notes (MIDI channel 10) are left out: they don't fit melodic instruments.
struct Song: Equatable {
    struct Note: Equatable {
        var key: UInt8
        var velocity: UInt8
        /// Position in beats (quarter notes).
        var beat: Double
        var time: TimeInterval
        var duration: TimeInterval
    }

    struct Track: Identifiable, Equatable {
        let id: Int
        var name: String
        var notes: [Note]
    }

    /// Only tracks that have notes.
    var tracks: [Track]

    /// The track most likely to carry the melody: the one with the highest average pitch.
    var melodyTrackID: Int? {
        tracks.max { $0.averageKey < $1.averageKey }?.id
    }
}

extension Song.Track {
    var averageKey: Double {
        Double(notes.reduce(0) { $0 + Int($1.key) }) / Double(max(notes.count, 1))
    }
}

extension Song {
    private static let drumChannel: UInt8 = 9
    private static let trackNameMetaEvent: UInt8 = 0x03

    init(midiFile url: URL) throws {
        var sequence: MusicSequence?
        try check(NewMusicSequence(&sequence))
        guard let sequence else { throw MIDIFileError.unreadable }
        defer { DisposeMusicSequence(sequence) }
        try check(MusicSequenceFileLoad(sequence, url as CFURL, .midiType, []))

        var trackCount: UInt32 = 0
        try check(MusicSequenceGetTrackCount(sequence, &trackCount))
        tracks = try (0..<trackCount).compactMap { index in
            var track: MusicTrack?
            try check(MusicSequenceGetIndTrack(sequence, index, &track))
            guard let track else { return nil }
            let parsed = try Self.parse(track, id: Int(index), in: sequence)
            return parsed.notes.isEmpty ? nil : parsed
        }
    }

    private static func parse(_ track: MusicTrack, id: Int, in sequence: MusicSequence) throws -> Track {
        var iterator: MusicEventIterator?
        try check(NewMusicEventIterator(track, &iterator))
        guard let iterator else { throw MIDIFileError.unreadable }
        defer { DisposeMusicEventIterator(iterator) }

        func seconds(atBeat beat: Double) throws -> TimeInterval {
            var seconds: Float64 = 0
            try check(MusicSequenceGetSecondsForBeats(sequence, beat, &seconds))
            return seconds
        }

        var result = Track(id: id, name: "Track \(id + 1)", notes: [])
        var hasEvent: DarwinBoolean = false
        try check(MusicEventIteratorHasCurrentEvent(iterator, &hasEvent))
        while hasEvent.boolValue {
            var beat: MusicTimeStamp = 0
            var type: MusicEventType = 0
            var data: UnsafeRawPointer?
            var size: UInt32 = 0
            try check(MusicEventIteratorGetEventInfo(iterator, &beat, &type, &data, &size))
            let event = data.map { UnsafeRawBufferPointer(start: $0, count: Int(size)) }

            if type == kMusicEventType_MIDINoteMessage, let event, event.count >= MemoryLayout<MIDINoteMessage>.size {
                let message = event.loadUnaligned(as: MIDINoteMessage.self)
                if message.channel != drumChannel {
                    let time = try seconds(atBeat: beat)
                    result.notes.append(Note(
                        key: message.note,
                        velocity: message.velocity,
                        beat: beat,
                        time: time,
                        duration: try seconds(atBeat: beat + Double(message.duration)) - time
                    ))
                }
            } else if type == kMusicEventType_Meta, let event, let name = trackName(fromMetaEvent: event) {
                result.name = name
            }

            try check(MusicEventIteratorNextEvent(iterator))
            try check(MusicEventIteratorHasCurrentEvent(iterator, &hasEvent))
        }
        return result
    }

    /// Reads fields one by one: the event's text follows its header and may be shorter than `MIDIMetaEvent`.
    private static func trackName(fromMetaEvent event: UnsafeRawBufferPointer) -> String? {
        let headerSize = MemoryLayout<MIDIMetaEvent>.offset(of: \.data)!
        let lengthOffset = MemoryLayout<MIDIMetaEvent>.offset(of: \.dataLength)!
        guard event.count >= headerSize,
              event.loadUnaligned(fromByteOffset: 0, as: UInt8.self) == trackNameMetaEvent else { return nil }
        let length = Int(event.loadUnaligned(fromByteOffset: lengthOffset, as: UInt32.self))
        guard headerSize + length <= event.count else { return nil }
        let bytes = UnsafeRawBufferPointer(rebasing: event[headerSize..<headerSize + length])
        // MIDI files rarely declare an encoding; older ones are usually Latin-1.
        let name = String(bytes: bytes, encoding: .utf8) ?? String(bytes: bytes, encoding: .isoLatin1)
        return name?.trimmingCharacters(in: .whitespaces).nilIfEmpty
    }
}

enum MIDIFileError: Error {
    case unreadable
}

private func check(_ status: OSStatus) throws {
    guard status == noErr else { throw NSError(domain: NSOSStatusErrorDomain, code: Int(status)) }
}

private extension String {
    var nilIfEmpty: String? { isEmpty ? nil : self }
}
