import AppCore
import SwiftUI

public struct QuickKeyzSettingsView: View {
    public static let windowID = AppSettingsView<EmptyView>.windowID

    public init() {}

    public var body: some View {
        AppSettingsView(shortcutName: .toggleQuickKeyz)
    }
}
