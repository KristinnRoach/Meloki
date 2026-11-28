/// What key presses do while Meloki is enabled.
enum Mode: String, CaseIterable, Identifiable {
    /// Typing in any app steps through the chosen song (see `StepMode`).
    case song
    /// Typing in any app plays notes Meloki makes up (see `RandomMelody`).
    case generative
    /// A small panel takes keyboard focus and the letter keys play a piano (see `PianoKeyboard`).
    case free

    var id: Self { self }

    var title: String {
        switch self {
        case .song: "Song"
        case .generative: "Generative"
        case .free: "Free"
        }
    }
}
