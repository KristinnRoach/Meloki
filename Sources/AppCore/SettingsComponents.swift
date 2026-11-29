import AppKit
import KeyboardShortcuts
import ServiceManagement
import SwiftUI

/// Standard settings form for a menu bar app: global toggle shortcut, launch at login, and optional extra rows.
public struct AppSettingsView<ExtraContent: View>: View {
    public static var windowID: String { "settings" }

    private let shortcutLabel: String
    private let shortcutName: KeyboardShortcuts.Name
    private let extraContent: ExtraContent

    @State private var loginItemStatus = SMAppService.mainApp.status
    @State private var loginItemError: String?

    public init(
        shortcutLabel: String = "Turn on or off:",
        shortcutName: KeyboardShortcuts.Name,
        @ViewBuilder extraContent: () -> ExtraContent
    ) {
        self.shortcutLabel = shortcutLabel
        self.shortcutName = shortcutName
        self.extraContent = extraContent()
    }

    public var body: some View {
        Form {
            KeyboardShortcuts.Recorder(shortcutLabel, name: shortcutName)
            Toggle("Launch at login", isOn: launchesAtLogin)
            if loginItemStatus == .requiresApproval {
                LabeledContent("Needs your approval in System Settings") {
                    Button("Open System Settings") { SMAppService.openSystemSettingsLoginItems() }
                }
            }
            if let loginItemError {
                Text(loginItemError).foregroundStyle(.red)
            }
            extraContent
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

extension AppSettingsView where ExtraContent == EmptyView {
    public init(
        shortcutLabel: String = "Turn on or off:",
        shortcutName: KeyboardShortcuts.Name
    ) {
        self.init(shortcutLabel: shortcutLabel, shortcutName: shortcutName) { EmptyView() }
    }
}

/// Menu item that activates the app and opens its Settings window.
public struct SettingsButton: View {
    @Environment(\.openWindow) private var openWindow
    private let windowID: String

    public init(windowID: String = AppSettingsView<EmptyView>.windowID) {
        self.windowID = windowID
    }

    public var body: some View {
        Button("Settings…") {
            NSApp.activate()
            openWindow(id: windowID)
        }
        .keyboardShortcut(",")
    }
}
