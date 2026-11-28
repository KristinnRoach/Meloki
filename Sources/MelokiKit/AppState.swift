import AppKit
import KeyboardShortcuts
import Observation

extension KeyboardShortcuts.Name {
    static let toggleEnabled = Self("toggleEnabled", initial: .init(.m, modifiers: [.control, .option]))
}

/// App-wide state shared by the menu, the key listener and (later) the audio engine.
@MainActor
@Observable
public final class AppState {
    private enum Key {
        static let isEnabled = "isEnabled"
    }

    /// Master switch: when off, key presses play nothing.
    public var isEnabled: Bool {
        didSet {
            defaults.set(isEnabled, forKey: Key.isEnabled)
            updateKeyListening()
        }
    }

    public enum ListeningStatus {
        case off, listening, needsPermission, failed
    }

    public private(set) var listeningStatus = ListeningStatus.off

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let isLive: Bool
    @ObservationIgnored private let keyListener = KeyListener()
    @ObservationIgnored private var startListeningTask: Task<Void, Never>?

    /// - Parameter isLive: false in tests, to skip global hotkeys and key listening.
    public init(defaults: UserDefaults = .standard, isLive: Bool = true) {
        self.defaults = defaults
        self.isLive = isLive
        isEnabled = defaults.object(forKey: Key.isEnabled) as? Bool ?? true
        guard isLive else { return }
        KeyboardShortcuts.onKeyUp(for: .toggleEnabled) { [weak self] in
            self?.isEnabled.toggle()
        }
        updateKeyListening()
    }

    public func openInputMonitoringSettings() {
        let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent")!
        NSWorkspace.shared.open(url)
    }

    /// Listens while enabled. Without permission, asks for it and waits until it is granted.
    func updateKeyListening() {
        guard isLive else { return }
        startListeningTask?.cancel()
        guard isEnabled else {
            keyListener.stop()
            listeningStatus = .off
            return
        }
        KeyListener.requestPermission()
        startListeningTask = Task { [weak self] in
            while !Task.isCancelled, let self {
                if KeyListener.hasPermission {
                    listeningStatus = keyListener.start() ? .listening : .failed
                    return
                }
                listeningStatus = .needsPermission
                try? await Task.sleep(for: .seconds(2))
            }
        }
    }
}
