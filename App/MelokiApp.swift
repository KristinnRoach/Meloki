import MelokiKit
import SwiftUI

@main
struct MelokiApp: App {
    var body: some Scene {
        MenuBarExtra("Meloki", systemImage: "music.note") {
            MenuContent()
        }
    }
}
