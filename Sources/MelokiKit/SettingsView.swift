import AppKit
import KeyboardShortcuts
import ServiceManagement
import SwiftUI

public struct SettingsView: View {
    public static let windowID = "settings"

    @State private var loginItemStatus = SMAppService.mainApp.status
    @State private var loginItemError: String?

    public init() {}

    public var body: some View {
        Form {
            recorder("Turn on or off:", name: .toggleEnabled, other: .toggleFreeMode, otherTitle: "Free mode")
            recorder("Free mode:", name: .toggleFreeMode, other: .toggleEnabled, otherTitle: "Turn on or off")
            Toggle("Launch at login", isOn: launchesAtLogin)
            if loginItemStatus == .requiresApproval {
                LabeledContent("Needs your approval in System Settings") {
                    Button("Open System Settings") { SMAppService.openSystemSettingsLoginItems() }
                }
            }
            if let loginItemError {
                Text(loginItemError).foregroundStyle(.red)
            }
        }
        .formStyle(.grouped)
        .frame(width: 380)
        .fixedSize()
        // The user may change login items in System Settings while this window is open.
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            loginItemStatus = SMAppService.mainApp.status
        }
    }

    private var launchesAtLogin: Binding<Bool> {
        Binding {
            loginItemStatus == .enabled || loginItemStatus == .requiresApproval
        } set: { launches in
            do {
                if launches {
                    try SMAppService.mainApp.register()
                } else {
                    try SMAppService.mainApp.unregister()
                }
                loginItemError = nil
            } catch {
                loginItemError = error.localizedDescription
            }
            loginItemStatus = SMAppService.mainApp.status
        }
    }

    /// A recorder that refuses the shortcut already used by the other action.
    private func recorder(
        _ title: String, name: KeyboardShortcuts.Name, other: KeyboardShortcuts.Name, otherTitle: String
    ) -> some View {
        KeyboardShortcuts.Recorder(title, name: name)
            .shortcutValidation { shortcut in
                let reason = "Already used for \(otherTitle)."
                return shortcut == other.shortcut ? .disallow(reason: reason) : .allow
            }
    }
}
