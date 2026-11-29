import AppKit
import SwiftUI

/// Small non-activating floating panel that takes keyboard focus so key presses stay inside the app
/// without activating it. The frontmost app stays frontmost and gets keys back when the panel hides.
@MainActor
public final class FloatingKeyPanel: NSPanel {
    public var onKeyDown: (_ keyCode: UInt16) -> Void = { _ in }
    public var onKeyUp: (_ keyCode: UInt16) -> Void = { _ in }
    /// Called on Esc, or when the panel loses (or never gets) keyboard focus. Not called by `hide()`.
    public var onDismiss: () -> Void = {}

    /// False after `hide()`, so a show still waiting for a menu to close is skipped.
    private var wantsToShow = false
    private var focusCheck: Task<Void, Never>?

    public init(content: some View) {
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        level = .floating
        // Menu bar apps are usually not active, so the default would hide the panel right away.
        hidesOnDeactivate = false
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        contentView = NSHostingView(rootView: content)
    }

    public override var canBecomeKey: Bool { true }

    /// Waits until an open menu closes (menus run the run loop in event tracking mode),
    /// so enabling from the menu bar doesn't lose focus when the menu goes away.
    public func show() {
        wantsToShow = true
        RunLoop.main.perform(inModes: [.default]) { [weak self] in
            MainActor.assumeIsolated { self?.showNow() }
        }
    }

    public func hide() {
        wantsToShow = false
        focusCheck?.cancel()
        orderOut(nil)
    }

    private func showNow() {
        guard wantsToShow, !isVisible else { return }
        if let contentView, let screen = NSScreen.main {
            let size = contentView.fittingSize
            let frame = screen.visibleFrame
            setFrame(
                NSRect(
                    x: frame.midX - size.width / 2,
                    y: frame.maxY - size.height - 12,
                    width: size.width,
                    height: size.height
                ),
                display: true
            )
        }
        makeKeyAndOrderFront(nil)
        // If macOS still doesn't give the panel focus, keys go to the other app; turn off instead.
        focusCheck = Task { [weak self] in
            guard (try? await Task.sleep(for: .milliseconds(500))) != nil else { return }
            guard let self, isVisible, !isKeyWindow else { return }
            onDismiss()
        }
    }

    public override func keyDown(with event: NSEvent) {
        if !event.modifierFlags.intersection([.command, .control, .option]).isEmpty {
            super.keyDown(with: event)
        } else if !event.isARepeat && event.keyCode != KeyCode.escape {
            onKeyDown(event.keyCode)
        }
    }

    /// Esc acts on release, so its key-up doesn't land in the app that gets focus back.
    public override func keyUp(with event: NSEvent) {
        if event.keyCode == KeyCode.escape {
            onDismiss()
        } else {
            onKeyUp(event.keyCode)
        }
    }

    public override func resignKey() {
        super.resignKey()
        if wantsToShow { onDismiss() }
    }
}
