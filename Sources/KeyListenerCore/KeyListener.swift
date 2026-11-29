import AppKit
import CoreGraphics
import Foundation

/// Observes key presses in all apps via a listen-only event tap.
/// Needs the Input Monitoring permission; never blocks or changes events.
@MainActor
public final class KeyListener {
    public var onKeyDown: (_ keyCode: UInt16, _ flags: CGEventFlags) -> Void = { _, _ in }
    public var onKeyUp: (_ keyCode: UInt16) -> Void = { _ in }

    private var tap: CFMachPort?

    public static var hasPermission: Bool { CGPreflightListenEventAccess() }

    /// Shows the system permission prompt (only once per app; later calls do nothing).
    public static func requestPermission() {
        CGRequestListenEventAccess()
    }

    public static func openPermissionSettings() {
        let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent")!
        NSWorkspace.shared.open(url)
    }

    public init() {}

    isolated deinit {
        stop()
    }

    /// Returns false when the tap can't be created, usually because permission is missing.
    @discardableResult
    public func start() -> Bool {
        guard tap == nil else { return true }
        let keyEvents = CGEventMask(1 << CGEventType.keyDown.rawValue | 1 << CGEventType.keyUp.rawValue)
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .listenOnly,
            eventsOfInterest: keyEvents,
            callback: eventTapCallback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else { return false }

        CFRunLoopAddSource(CFRunLoopGetMain(), CFMachPortCreateRunLoopSource(nil, tap, 0), .commonModes)
        self.tap = tap
        return true
    }

    /// Invalidating the tap also removes its run loop source.
    public func stop() {
        guard let tap else { return }
        CFMachPortInvalidate(tap)
        self.tap = nil
    }

    fileprivate func handle(_ type: CGEventType, keyCode: UInt16, flags: CGEventFlags, isRepeat: Bool) {
        switch type {
        case .keyDown where !isRepeat:
            onKeyDown(keyCode, flags)
        case .keyUp:
            onKeyUp(keyCode)
        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            if let tap { CGEvent.tapEnable(tap: tap, enable: true) }
        default:
            break
        }
    }
}

/// Runs on the main run loop (see `start()`), so it is safe to assume main-actor isolation.
private func eventTapCallback(
    proxy: CGEventTapProxy, type: CGEventType, event: CGEvent, userInfo: UnsafeMutableRawPointer?
) -> Unmanaged<CGEvent>? {
    if let userInfo {
        let listener = Unmanaged<KeyListener>.fromOpaque(userInfo).takeUnretainedValue()
        let keyCode = UInt16(event.getIntegerValueField(.keyboardEventKeycode))
        let flags = event.flags
        let isRepeat = event.getIntegerValueField(.keyboardEventAutorepeat) != 0
        MainActor.assumeIsolated { listener.handle(type, keyCode: keyCode, flags: flags, isRepeat: isRepeat) }
    }
    return Unmanaged.passUnretained(event)
}
