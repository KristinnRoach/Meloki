import SwiftUI

/// Menu picker for choosing how physical keys map to MIDI notes.
public struct KeymapPicker: View {
    @Bindable var instrument: KeyboardInstrumentController

    public init(instrument: KeyboardInstrumentController) {
        self.instrument = instrument
    }

    public var body: some View {
        Picker("Keymap: \(instrument.keymap.title)", selection: $instrument.keymap) {
            ForEach(Keymap.allCases) { Text($0.title).tag($0) }
        }
    }
}
