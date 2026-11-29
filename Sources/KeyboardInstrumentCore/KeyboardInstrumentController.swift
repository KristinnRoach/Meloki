import AppCore
import Observation
import SoundCore

/// Connects a floating key panel, a keyboard note layout, and a sound controller.
@MainActor
@Observable
public final class KeyboardInstrumentController {
    public private(set) var piano = PianoKeyboard()
    public var onDismiss: () -> Void = {}

    @ObservationIgnored private let sound: SoundController
    @ObservationIgnored private var panel: FloatingKeyPanel?

    public init(sound: SoundController, title: String, isLive: Bool = true) {
        self.sound = sound
        guard isLive else { return }
        let panel = FloatingKeyPanel(content: KeyboardInstrumentIndicator(title: title) { [weak self] in
            self?.piano.octave ?? 0
        })
        panel.onKeyDown = { [weak self] in self?.handleKeyDown($0) }
        panel.onKeyUp = { [weak self] in self?.handleKeyUp($0) }
        panel.onDismiss = { [weak self] in self?.onDismiss() }
        self.panel = panel
    }

    public func show() {
        panel?.show()
    }

    public func hide() {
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
            sound.hold([(note, velocity: 100)], for: keyCode)
        }
    }

    public func handleKeyUp(_ keyCode: UInt16) {
        sound.release(keyCode: keyCode)
    }
}
