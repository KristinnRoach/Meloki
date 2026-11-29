import AppKit
import CoreGraphics
import KeyboardShortcuts

extension KeyboardShortcuts.Shortcut {
    /// Matches a raw key-down event from `CGEventTap`, ignoring hardware, Caps Lock, numpad and Fn flags
    /// to line up with how `KeyboardShortcuts` registers Carbon hotkeys.
    public func matches(keyCode: UInt16, flags: CGEventFlags) -> Bool {
        var pressedModifiers: NSEvent.ModifierFlags = []
        if flags.contains(.maskControl) { pressedModifiers.insert(.control) }
        if flags.contains(.maskAlternate) { pressedModifiers.insert(.option) }
        if flags.contains(.maskShift) { pressedModifiers.insert(.shift) }
        if flags.contains(.maskCommand) { pressedModifiers.insert(.command) }
        return carbonKeyCode == Int(keyCode) && modifiers == pressedModifiers
    }
}
