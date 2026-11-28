import AppKit
import SwiftUI

/// Small floating indicator shown in free mode. It takes keyboard focus so key presses play notes
/// instead of typing into other apps, and hands focus back when hidden.
@MainActor
final class FreeModePanel: NSPanel {
    private static let escapeKeyCode: UInt16 = 53

    var onKeyDown: (_ keyCode: UInt16) -> Void = { _ in }
    var onKeyUp: (_ keyCode: UInt16) -> Void = { _ in }
    /// Called on Esc, or when the panel loses (or never gets) keyboard focus.
    var onDismiss: () -> Void = {}

    private var previousApp: NSRunningApplication?

    init(content: some View) {
        super.init(contentRect: .zero, styleMask: [.borderless], backing: .buffered, defer: true)
        level = .floating
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        contentView = NSHostingView(rootView: content)
    }

    override var canBecomeKey: Bool { true }

    func show() {
        previousApp = NSWorkspace.shared.frontmostApplication
        if let contentView, let screen = NSScreen.main {
            let size = contentView.fittingSize
            let frame = screen.visibleFrame
            setFrame(NSRect(x: frame.midX - size.width / 2, y: frame.maxY - size.height - 12, width: size.width, height: size.height), display: true)
        }
        NSApp.activate()
        makeKeyAndOrderFront(nil)
        // macOS may decline the activation; then keys still go to the other app.
        Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(500))
            guard let self, isVisible, !isKeyWindow else { return }
            onDismiss()
        }
    }

    /// Gives focus back to the previous app, unless the user already moved focus elsewhere.
    func hide() {
        let hadFocus = isKeyWindow
        orderOut(nil)
        if hadFocus, let previousApp {
            NSApp.yieldActivation(to: previousApp)
            previousApp.activate()
        }
        previousApp = nil
    }

    override func keyDown(with event: NSEvent) {
        if !event.modifierFlags.intersection([.command, .control, .option]).isEmpty {
            super.keyDown(with: event)
        } else if !event.isARepeat && event.keyCode != Self.escapeKeyCode {
            onKeyDown(event.keyCode)
        }
    }

    /// Esc acts on release, so its key-up doesn't land in the app that gets focus back.
    override func keyUp(with event: NSEvent) {
        if event.keyCode == Self.escapeKeyCode {
            onDismiss()
        } else {
            onKeyUp(event.keyCode)
        }
    }

    override func resignKey() {
        super.resignKey()
        onDismiss()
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
