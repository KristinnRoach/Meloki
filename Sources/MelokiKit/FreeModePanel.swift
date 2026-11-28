import AppKit
import SwiftUI

/// Small floating indicator shown in free mode. It takes keyboard focus so key presses play notes
/// instead of typing into other apps. It never activates Meloki, so the other app stays frontmost
/// and gets keys back when the panel hides.
@MainActor
final class FreeModePanel: NSPanel {
    var onKeyDown: (_ keyCode: UInt16) -> Void = { _ in }
    var onKeyUp: (_ keyCode: UInt16) -> Void = { _ in }
    /// Called on Esc, or when the panel loses (or never gets) keyboard focus. Not called by `hide()`.
    var onDismiss: () -> Void = {}

    /// False after `hide()`, so a show still waiting for a menu to close is skipped.
    private var wantsToShow = false
    private var focusCheck: Task<Void, Never>?

    init(content: some View) {
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        level = .floating
        // Meloki is never the active app, so the default would hide the panel right away.
        hidesOnDeactivate = false
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        contentView = NSHostingView(rootView: content)
    }

    override var canBecomeKey: Bool { true }

    /// Waits until an open menu closes (menus run the run loop in event tracking mode),
    /// so picking free mode from the menu bar doesn't lose focus when the menu goes away.
    func show() {
        wantsToShow = true
        RunLoop.main.perform(inModes: [.default]) { [weak self] in
            MainActor.assumeIsolated { self?.showNow() }
        }
    }

    func hide() {
        wantsToShow = false
        focusCheck?.cancel()
        orderOut(nil)
    }

    private func showNow() {
        guard wantsToShow, !isVisible else { return }
        if let contentView, let screen = NSScreen.main {
            let size = contentView.fittingSize
            let frame = screen.visibleFrame
            setFrame(NSRect(x: frame.midX - size.width / 2, y: frame.maxY - size.height - 12, width: size.width, height: size.height), display: true)
        }
        makeKeyAndOrderFront(nil)
        // If macOS still doesn't give the panel focus, keys go to the other app; turn off instead.
        focusCheck = Task { [weak self] in
            guard (try? await Task.sleep(for: .milliseconds(500))) != nil else { return }
            guard let self, isVisible, !isKeyWindow else { return }
            onDismiss()
        }
    }

    override func keyDown(with event: NSEvent) {
        if !event.modifierFlags.intersection([.command, .control, .option]).isEmpty {
            super.keyDown(with: event)
        } else if !event.isARepeat && event.keyCode != KeyListener.escapeKeyCode {
            onKeyDown(event.keyCode)
        }
    }

    /// Esc acts on release, so its key-up doesn't land in the app that gets focus back.
    override func keyUp(with event: NSEvent) {
        if event.keyCode == KeyListener.escapeKeyCode {
            onDismiss()
        } else {
            onKeyUp(event.keyCode)
        }
    }

    override func resignKey() {
        super.resignKey()
        if wantsToShow { onDismiss() }
    }
}

struct FreeModeIndicator: View {
    let octave: () -> Int

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "pianokeys")
            Text("Free Mode").fontWeight(.semibold)
            Text("Octave \(octave(), format: .number.sign(strategy: .always(includingZero: false)))")
                .monospacedDigit()
            Text("Z X octave · Esc exit").foregroundStyle(.secondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.regularMaterial, in: Capsule())
        .fixedSize()
    }
}
