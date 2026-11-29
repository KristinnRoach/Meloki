import QuickKeyzKit
import SwiftUI

@main
struct QuickKeyzApp: App {
    @State private var state = QuickKeyzState()

    var body: some Scene {
        MenuBarExtra {
            QuickKeyzMenuContent(state: state)
        } label: {
            QuickKeyzMenuBarIcon(isEnabled: state.isEnabled)
        }

        Window("QuickKeyz Settings", id: QuickKeyzSettingsView.windowID) {
            QuickKeyzSettingsView()
        }
        .windowResizability(.contentSize)
        .defaultLaunchBehavior(.suppressed)
        .restorationBehavior(.disabled)
    }
}
