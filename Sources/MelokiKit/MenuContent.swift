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
        Picker("Mode", selection: $state.mode) {
            ForEach(Mode.allCases) { Text($0.title).tag($0) }
        }
        .pickerStyle(.inline)
        Divider()
        SongMenu(state: state)
        SoundMenu(state: state)
        Picker("Volume: \(state.volume)%", selection: $state.volume) {
            ForEach(AppState.volumeLevels, id: \.self) { Text("\($0)%").tag($0) }
        }
        Divider()
        SettingsButton()
        Button("Quit Meloki") { NSApplication.shared.terminate(nil) }
            .keyboardShortcut("q")
    }
}

private struct SongMenu: View {
    @Bindable var state: AppState

    var body: some View {
        Menu("Song: \(state.songName.map(Self.title) ?? "Random Melody")") {
            Picker("Song", selection: $state.songName) {
                Text("Random Melody").tag(String?.none)
                ForEach(state.songNames, id: \.self) { Text(Self.title($0)).tag(Optional($0)) }
            }
            .pickerStyle(.inline)
            if state.songName != nil && state.song == nil {
                Text("Couldn't read this song")
            }
            Divider()
            Picker("Each Key Plays", selection: $state.stepMode) {
                ForEach(StepMode.allCases) { Text($0.title).tag($0) }
            }
            if state.stepMode == .melody, let song = state.song {
                Picker("Track", selection: $state.trackID) {
                    ForEach(song.tracks) { Text("\($0.name) (\($0.notes.count) notes)").tag(Optional($0.id)) }
                }
            }
            Button("Restart Song") { state.restartSong() }
                .disabled(state.song == nil)
            Divider()
            Button("Add MIDI Files…") { state.addSongs() }
            Button("Show Songs Folder") { state.songLibrary.showInFinder() }
        }
    }

    private static func title(_ fileName: String) -> String {
        URL(filePath: fileName).deletingPathExtension().lastPathComponent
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

private struct SettingsButton: View {
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Button("Settings…") {
            NSApp.activate()
            openWindow(id: SettingsView.windowID)
        }
        .keyboardShortcut(",")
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
