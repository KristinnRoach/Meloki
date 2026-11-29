import AppCore
import CoreGraphics
import KeyboardShortcuts
import Testing

struct ShortcutMatchingTests {
    @Test func shortcutMatchingIgnoresNonShortcutEventFlags() {
        let toggleEnabled = KeyboardShortcuts.Shortcut(.m, modifiers: [.control, .option])
        let mKey = UInt16(KeyboardShortcuts.Key.m.rawValue)
        let pKey = UInt16(KeyboardShortcuts.Key.p.rawValue)

        #expect(toggleEnabled.matches(keyCode: mKey, flags: [.maskControl, .maskAlternate]))
        // Real CGEvent flags include non-coalesced, Caps Lock, numpad, and Fn bits.
        #expect(toggleEnabled.matches(
            keyCode: mKey,
            flags: [.maskControl, .maskAlternate, .maskNonCoalesced, .maskAlphaShift, .maskSecondaryFn]
        ))
        #expect(!toggleEnabled.matches(keyCode: mKey, flags: [.maskControl]))
        #expect(!toggleEnabled.matches(keyCode: mKey, flags: [.maskControl, .maskAlternate, .maskShift]))
        #expect(!toggleEnabled.matches(keyCode: pKey, flags: [.maskControl, .maskAlternate]))

        let bareFunctionKey = KeyboardShortcuts.Shortcut(.f12, modifiers: [])
        let f12Key = UInt16(KeyboardShortcuts.Key.f12.rawValue)
        #expect(bareFunctionKey.matches(keyCode: f12Key, flags: [.maskSecondaryFn, .maskNonCoalesced]))
    }
}
