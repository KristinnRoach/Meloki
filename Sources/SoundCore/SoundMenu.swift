import SwiftUI

/// Menu submenu for choosing a sound bank (.sf2/.dls) and General MIDI instrument.
public struct SoundMenu: View {
    @Bindable var sound: SoundController

    public init(sound: SoundController) {
        self.sound = sound
    }

    public var body: some View {
        Menu("Sound: \(GeneralMIDI.instrumentName(program: sound.program))") {
            Picker("Sound Bank", selection: $sound.soundBankName) {
                Text("Built-in").tag(String?.none)
                ForEach(sound.soundBankNames, id: \.self) { Text($0).tag(Optional($0)) }
            }
            .pickerStyle(.inline)
            if sound.isUsingBuiltInFallback {
                Text("Instrument not in this bank, using built-in")
            }
            Divider()
            ForEach(GeneralMIDI.families) { family in
                Picker(family.name, selection: $sound.program) {
                    ForEach(family.programs, id: \.self) { program in
                        Text(GeneralMIDI.instrumentName(program: program)).tag(program)
                    }
                }
            }
            Divider()
            Button("Add SoundFont…") { sound.addSoundBanks() }
            Button("Show Sounds Folder") { sound.soundLibrary.showInFinder() }
        }
    }
}

/// Menu picker for the synth's output volume.
public struct VolumePicker: View {
    @Bindable var sound: SoundController

    public init(sound: SoundController) {
        self.sound = sound
    }

    public var body: some View {
        Picker("Volume: \(sound.volume)%", selection: $sound.volume) {
            ForEach(SoundController.volumeLevels, id: \.self) { Text("\($0)%").tag($0) }
        }
    }
}
