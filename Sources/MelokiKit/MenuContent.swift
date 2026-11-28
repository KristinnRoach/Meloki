import AppKit
import SwiftUI

/// Contents of the menu bar dropdown.
public struct MenuContent: View {
    public init() {}

    public var body: some View {
        Text("Meloki")
        Divider()
        Button("Quit Meloki") { NSApplication.shared.terminate(nil) }
            .keyboardShortcut("q")
    }
}
