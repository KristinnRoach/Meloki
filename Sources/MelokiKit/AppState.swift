import Foundation
import KeyboardShortcuts
import Observation

extension KeyboardShortcuts.Name {
    static let toggleEnabled = Self("toggleEnabled", initial: .init(.m, modifiers: [.control, .option]))
}

/// App-wide state shared by the menu and (later) the key listener and audio engine.
@MainActor
@Observable
public final class AppState {
    private enum Key {
        static let isEnabled = "isEnabled"
    }

    /// Master switch: when off, key presses play nothing.
    public var isEnabled: Bool {
        didSet { defaults.set(isEnabled, forKey: Key.isEnabled) }
    }

    @ObservationIgnored private let defaults: UserDefaults

    /// - Parameter registerHotkeys: false in tests, to avoid registering system-wide hotkeys.
    public init(defaults: UserDefaults = .standard, registerHotkeys: Bool = true) {
        self.defaults = defaults
        isEnabled = defaults.object(forKey: Key.isEnabled) as? Bool ?? true
        if registerHotkeys {
            KeyboardShortcuts.onKeyUp(for: .toggleEnabled) { [weak self] in
                self?.isEnabled.toggle()
            }
        }
    }
}
