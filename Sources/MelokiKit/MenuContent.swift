import AppCore
import AppKit
import KeyboardInstrumentCore
import KeyboardShortcuts
import KeyListenerCore
import SoundCore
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
        InputMonitoringMenuItems(monitor: state.keyMonitor)
        Picker("Mode", selection: $state.mode) {
            ForEach(Mode.allCases) { Text($0.title).tag($0) }
        }
        .pickerStyle(.inline)
        Divider()
        SongMenu(state: state)
        KeymapPicker(instrument: state.instrument)
        SoundMenu(sound: state.sound)
        VolumePicker(sound: state.sound)
        Divider()
        SettingsButton(windowID: SettingsView.windowID)
        Button("Quit Meloki") { NSApplication.shared.terminate(nil) }
            .keyboardShortcut("q")
    }
}

private struct SongMenu: View {
    @Bindable var state: AppState

    var body: some View {
        Menu("Song: \(state.songName.map(Self.title) ?? "None")") {
            Picker("Song", selection: $state.songName) {
                Text("None").tag(String?.none)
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
