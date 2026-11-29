import AppCore
import SwiftUI

public struct SettingsView: View {
    public static let windowID = AppSettingsView<EmptyView>.windowID

    public init() {}

    public var body: some View {
        AppSettingsView(shortcutName: .toggleEnabled)
    }
}
