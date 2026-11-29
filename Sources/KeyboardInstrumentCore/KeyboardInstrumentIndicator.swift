import SwiftUI

/// Compact floating pill shown while the keyboard instrument is active.
public struct KeyboardInstrumentIndicator: View {
    private let title: String
    private let octave: () -> Int

    public init(title: String, octave: @escaping () -> Int) {
        self.title = title
        self.octave = octave
    }

    public var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "pianokeys")
            Text(title).fontWeight(.semibold)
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
