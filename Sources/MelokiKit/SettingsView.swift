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
            KeyboardShortcuts.Recorder("Turn on or off:", name: .toggleEnabled)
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
}
