import Foundation
import KeyboardInstrumentCore
import KeyboardShortcuts
import Observation
import SoundCore

extension KeyboardShortcuts.Name {
    static let toggleQuickKeyz = Self("quickKeyzToggleEnabled", initial: .init(.k, modifiers: [.control, .option]))
}

/// App-wide state for QuickKeyz: a floating keyboard piano always one shortcut away.
@MainActor
@Observable
public final class QuickKeyzState {
    /// Turns the keyboard piano on or off. Always starts off at launch since it takes keyboard focus.
    public var isEnabled = false {
        didSet {
            guard isEnabled != oldValue else { return }
            updateActive()
        }
    }

    public let sound: SoundController
    public let instrument: KeyboardInstrumentController

    /// - Parameter isLive: false in tests, to skip global hotkeys, floating panel, and audio.
    public init(
        defaults: UserDefaults = .standard,
        libraryDirectory: URL = .applicationSupportDirectory.appending(path: "QuickKeyz"),
        isLive: Bool = true
    ) {
        let sound = SoundController(
            defaults: defaults,
            soundsDirectory: libraryDirectory.appending(path: "Sounds"),
            isLive: isLive
        )
        self.sound = sound
        let instrument = KeyboardInstrumentController(defaults: defaults, sound: sound, title: "QuickKeyz", isLive: isLive)
        self.instrument = instrument
        guard isLive else { return }

        KeyboardShortcuts.onKeyUp(for: .toggleQuickKeyz) { [weak self] in
            self?.isEnabled.toggle()
        }
        instrument.onDismiss = { [weak self] in self?.isEnabled = false }
    }

    private func updateActive() {
        sound.stopAllNotes()
        if isEnabled {
            instrument.show()
        } else {
            instrument.hide()
        }
    }
}
