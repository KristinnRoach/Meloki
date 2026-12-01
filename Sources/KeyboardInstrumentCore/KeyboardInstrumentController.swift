import AppCore
import Foundation
import Observation
import SoundCore

/// Connects a floating key panel, a keyboard note layout, and a sound controller.
@MainActor
@Observable
public final class KeyboardInstrumentController {
    private enum Key {
        static let keymap = "keymap"
    }

    public private(set) var piano: PianoKeyboard

    public var keymap: Keymap {
        didSet {
            guard keymap != oldValue else { return }
            defaults.set(keymap.rawValue, forKey: Key.keymap)
            piano.keymap = keymap
            releaseHeldKeys()
        }
    }

    public var onDismiss: () -> Void = {}

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let sound: SoundController
    @ObservationIgnored private var panel: FloatingKeyPanel?
    @ObservationIgnored private var heldKeys: Set<UInt16> = []

    public init(
        defaults: UserDefaults = .standard,
        sound: SoundController,
        title: String,
        isLive: Bool = true
    ) {
        self.defaults = defaults
        self.sound = sound
        let storedKeymap = defaults.string(forKey: Key.keymap).flatMap(Keymap.init) ?? .default
        self.keymap = storedKeymap
        self.piano = PianoKeyboard(keymap: storedKeymap)
        guard isLive else { return }
        let panel = FloatingKeyPanel(
            content: KeyboardInstrumentIndicator(
                title: title,
                keymap: { [weak self] in self?.keymap ?? .default },
                octave: { [weak self] in self?.piano.octave ?? 0 }
            )
        )
        panel.onKeyDown = { [weak self] in self?.handleKeyDown($0) }
        panel.onKeyUp = { [weak self] in self?.handleKeyUp($0) }
        panel.onDismiss = { [weak self] in self?.onDismiss() }
        self.panel = panel
    }

    public func show() {
        panel?.show()
    }

    public func hide() {
        heldKeys.removeAll()
        panel?.hide()
    }

    public func handleKeyDown(_ keyCode: UInt16) {
        switch keyCode {
        case PianoKeyboard.octaveDownKeyCode:
            piano.shiftOctave(by: -1)
        case PianoKeyboard.octaveUpKeyCode:
            piano.shiftOctave(by: 1)
        default:
            guard let note = piano.note(forKeyCode: keyCode) else { return }
            heldKeys.insert(keyCode)
            sound.hold([(note, velocity: 100)], for: keyCode)
        }
    }

    public func handleKeyUp(_ keyCode: UInt16) {
        heldKeys.remove(keyCode)
        sound.release(keyCode: keyCode)
    }

    private func releaseHeldKeys() {
        for keyCode in heldKeys {
            sound.release(keyCode: keyCode)
        }
        heldKeys.removeAll()
    }
}
