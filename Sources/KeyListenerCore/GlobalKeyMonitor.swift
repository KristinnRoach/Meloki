import CoreGraphics
import Observation
import SwiftUI

/// Manages a `KeyListener` along with Input Monitoring permission requests and retry polling.
@MainActor
@Observable
public final class GlobalKeyMonitor {
    public enum Status: Equatable, Sendable {
        case off, listening, needsPermission, failed
    }

    public private(set) var status = Status.off
    public var onKeyDown: (_ keyCode: UInt16, _ flags: CGEventFlags) -> Void = { _, _ in }
    public var onKeyUp: (_ keyCode: UInt16) -> Void = { _ in }

    @ObservationIgnored private let isLive: Bool
    @ObservationIgnored private let listener = KeyListener()
    @ObservationIgnored private var startTask: Task<Void, Never>?

    public init(isLive: Bool = true) {
        self.isLive = isLive
        listener.onKeyDown = { [weak self] in self?.onKeyDown($0, $1) }
        listener.onKeyUp = { [weak self] in self?.onKeyUp($0) }
    }

    isolated deinit {
        startTask?.cancel()
        listener.stop()
    }

    /// Starts listening. Without permission, prompts once and polls until Input Monitoring is granted.
    public func start() {
        guard isLive else { return }
        startTask?.cancel()
        KeyListener.requestPermission()
        startTask = Task { [weak self] in
            while !Task.isCancelled, let self {
                if KeyListener.hasPermission {
                    status = listener.start() ? .listening : .failed
                    return
                }
                status = .needsPermission
                try? await Task.sleep(for: .seconds(2))
            }
        }
    }

    public func stop() {
        startTask?.cancel()
        startTask = nil
        listener.stop()
        status = .off
    }

    public func openPermissionSettings() {
        KeyListener.openPermissionSettings()
    }
}

/// Menu actions shown when Input Monitoring permission is missing or tap creation failed.
public struct InputMonitoringMenuItems: View {
    private let monitor: GlobalKeyMonitor

    public init(monitor: GlobalKeyMonitor) {
        self.monitor = monitor
    }

    public var body: some View {
        switch monitor.status {
        case .needsPermission:
            Button("Allow Input Monitoring…") { monitor.openPermissionSettings() }
        case .failed:
            Button("Retry Listening") { monitor.start() }
        case .off, .listening:
            EmptyView()
        }
    }
}
