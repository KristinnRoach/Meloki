import Foundation
import MIDICore

/// How key presses step through a song.
enum StepMode: String, CaseIterable, Identifiable {
    /// Each key plays the next note or chord of one track.
    case melody
    /// Each key plays everything that starts at the next point in time, across all tracks.
    case allTracks
    /// Each key plays the next beat of all tracks, in the song's own rhythm.
    /// The beat's first note plays right on the key press, and beats without notes are skipped.
    case beat

    var id: Self { self }

    var title: String {
        switch self {
        case .melody: "Next Note (One Track)"
        case .allTracks: "Next Note (All Tracks)"
        case .beat: "Next Beat"
        }
    }

    /// Otherwise notes play for their length in the song.
    var holdsNotesUntilKeyUp: Bool { self != .beat }
}

/// A note within a step, timed from the key press.
struct StepNote: Equatable {
    var key: UInt8
    var velocity: UInt8
    var delay: TimeInterval
    var duration: TimeInterval
}

typealias Step = [StepNote]

extension Song {
    /// Notes this close together (in beats) count as one chord.
    static let chordTolerance = 1.0 / 32

    func steps(mode: StepMode, trackID: Int?) -> [Step] {
        switch mode {
        case .melody:
            let notes = tracks.first { $0.id == trackID }?.notes ?? []
            return Self.chords(in: notes)
        case .allTracks:
            return Self.chords(in: tracks.flatMap(\.notes))
        case .beat:
            return Self.group(tracks.flatMap(\.notes)) { Int($0.beat) == Int($1.beat) }.map { notes in
                notes.map { StepNote(key: $0.key, velocity: $0.velocity, delay: $0.time - notes[0].time, duration: $0.duration) }
            }
        }
    }

    /// Notes that start together, played at once and without repeated keys.
    private static func chords(in notes: [Note]) -> [Step] {
        group(notes) { $1.beat - $0.beat < chordTolerance }.map { notes in
            var seen = Set<UInt8>()
            return notes.filter { seen.insert($0.key).inserted }.map {
                StepNote(key: $0.key, velocity: $0.velocity, delay: 0, duration: $0.duration)
            }
        }
    }

    /// Sorts notes by time and splits them into runs where `belongsWith(firstOfRun, note)` holds.
    private static func group(_ notes: [Note], belongsWith: (Note, Note) -> Bool) -> [[Note]] {
        var groups: [[Note]] = []
        for note in notes.sorted(by: { $0.beat < $1.beat }) {
            if let first = groups.last?.first, belongsWith(first, note) {
                groups[groups.count - 1].append(note)
            } else {
                groups.append([note])
            }
        }
        return groups
    }
}
