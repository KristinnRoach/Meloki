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
        SoundMenu(state: state)
        Divider()
        Button("Quit Meloki") { NSApplication.shared.terminate(nil) }
            .keyboardShortcut("q")
    }
}

private struct SoundMenu: View {
    @Bindable var state: AppState

    var body: some View {
        Menu("Sound: \(GeneralMIDI.instrumentName(program: state.program))") {
            Picker("Sound Bank", selection: $state.soundBankName) {
                Text("Built-in").tag(String?.none)
                ForEach(state.soundBankNames, id: \.self) { Text($0).tag(Optional($0)) }
            }
            .pickerStyle(.inline)
            if state.isUsingBuiltInFallback {
                Text("Instrument not in this bank, using built-in")
            }
            Divider()
            ForEach(GeneralMIDI.families) { family in
                Picker(family.name, selection: $state.program) {
                    ForEach(family.programs, id: \.self) { program in
                        Text(GeneralMIDI.instrumentName(program: program)).tag(program)
                    }
                }
            }
            Divider()
            Button("Add SoundFont…") { state.addSoundBanks() }
            Button("Show Sounds Folder") { state.soundLibrary.showInFinder() }
        }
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
