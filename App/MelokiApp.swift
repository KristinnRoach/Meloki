import MelokiKit
import SwiftUI

@main
struct MelokiApp: App {
    @State private var state = AppState()

    var body: some Scene {
        MenuBarExtra {
            MenuContent(state: state)
        } label: {
            MenuBarIcon(isEnabled: state.isEnabled)
        }
    }
}
