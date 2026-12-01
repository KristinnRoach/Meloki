import AppCore
import AppKit
import KeyboardInstrumentCore
import KeyboardShortcuts
import SoundCore
import SwiftUI

/// Contents of the QuickKeyz menu bar dropdown.
public struct QuickKeyzMenuContent: View {
    @Bindable var state: QuickKeyzState

    public init(state: QuickKeyzState) {
        self.state = state
    }

    public var body: some View {
        Toggle("Enabled", isOn: $state.isEnabled)
            .globalKeyboardShortcut(.toggleQuickKeyz)
        Divider()
        KeymapPicker(instrument: state.instrument)
        SoundMenu(sound: state.sound)
        VolumePicker(sound: state.sound)
        Divider()
        SettingsButton(windowID: QuickKeyzSettingsView.windowID)
        Button("Quit QuickKeyz") { NSApplication.shared.terminate(nil) }
            .keyboardShortcut("q")
    }
}

/// Menu bar icon; inverted when enabled.
public struct QuickKeyzMenuBarIcon: View {
    let isEnabled: Bool

    public init(isEnabled: Bool) {
        self.isEnabled = isEnabled
    }

    public var body: some View {
        Image(systemName: isEnabled ? "pianokeys.inverse" : "pianokeys")
    }
}
