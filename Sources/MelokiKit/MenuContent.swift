import AppKit
import KeyboardShortcuts
import SwiftUI

/// Contents of the menu bar dropdown.
public struct MenuContent: View {
    @Bindable var state: AppState

    public init(state: AppState) {
        self.state = state
    }

    public var body: some View {
        Toggle("Enabled", isOn: $state.isEnabled)
            .globalKeyboardShortcut(.toggleEnabled)
        switch state.listeningStatus {
        case .needsPermission:
            Button("Allow Input Monitoring…") { state.openInputMonitoringSettings() }
        case .failed:
            Button("Retry Listening") { state.updateKeyListening() }
        case .off, .listening:
            EmptyView()
        }
        Divider()
        Button("Quit Meloki") { NSApplication.shared.terminate(nil) }
            .keyboardShortcut("q")
    }
}

/// Menu bar icon; slashed when disabled.
public struct MenuBarIcon: View {
    let isEnabled: Bool

    public init(isEnabled: Bool) {
        self.isEnabled = isEnabled
    }

    public var body: some View {
        Image(systemName: isEnabled ? "music.note" : "music.note.slash")
    }
}
