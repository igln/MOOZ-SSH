import Combine
import Foundation
import NetworkExtension

class VPNManager: ObservableObject {
    static let shared = VPNManager()

    @Published var isConnected = false
    @Published var status: NEVPNStatus = .disconnected

    private var manager: NETunnelProviderManager?

    private init() {
        loadManager()
    }

    private func loadManager() {
        NETunnelProviderManager.loadAllFromPreferences { [weak self] managers, error in
            guard let self = self else { return }

            if let error = error {
                print("Error loading preferences: \(error.localizedDescription)")
                return
            }

            self.manager = managers?.first ?? NETunnelProviderManager()
            self.setupManager()
        }
    }

    private func setupManager() {
        guard let manager = manager else { return }

        manager.localizedDescription = "MOOZ SSH VPN"

        let proto = NETunnelProviderProtocol()
        // Hardcoded Bundle ID to ensure match with Project Settings
        let bundleID = "dev.igln.MOOZ-SSH.PacketTunnel"
        print("Configuring VPN with Provider Bundle ID: \(bundleID)")

        proto.providerBundleIdentifier = bundleID
        proto.serverAddress = "127.0.0.1"  // Local proxy address

        manager.protocolConfiguration = proto
        manager.isEnabled = true

        print("Saving VPN preferences...")

        manager.saveToPreferences { error in
            if let error = error {
                print("Error saving preferences: \(error.localizedDescription)")
            }
        }

        // Observe status changes
        NotificationCenter.default.addObserver(
            self, selector: #selector(statusDidChange), name: .NEVPNStatusDidChange,
            object: manager.connection)
    }

    @objc private func statusDidChange(_ notification: Notification) {
        guard let connection = notification.object as? NEVPNConnection else { return }
        DispatchQueue.main.async {
            self.status = connection.status
            self.isConnected = connection.status == .connected
        }
    }

    func connect(config: SSHConfig) {
        // Remove all existing managers to ensure a clean slate
        NETunnelProviderManager.loadAllFromPreferences { [weak self] managers, error in
            guard let self = self else { return }

            let group = DispatchGroup()

            managers?.forEach { manager in
                group.enter()
                manager.removeFromPreferences { _ in
                    group.leave()
                }
            }

            group.notify(queue: .main) {
                self.createAndConnect(config: config)
            }
        }
    }

    private func createAndConnect(config: SSHConfig) {
        let manager = NETunnelProviderManager()
        self.manager = manager

        manager.localizedDescription = "MOOZ SSH VPN"

        let proto = NETunnelProviderProtocol()

        guard let appBundleID = Bundle.main.bundleIdentifier else {
            print("Error: Could not get App Bundle ID")
            return
        }
        let bundleID = appBundleID + ".PacketTunnel"
        print("Configuring VPN with Provider Bundle ID: \(bundleID)")

        proto.providerBundleIdentifier = bundleID
        proto.serverAddress = config.host.isEmpty ? "127.0.0.1" : config.host

        manager.protocolConfiguration = proto
        manager.isEnabled = true

        manager.saveToPreferences { [weak self] error in
            if let error = error {
                print("Error saving preferences: \(error.localizedDescription)")
                return
            }

            // Load again to get the valid reference
            manager.loadFromPreferences { error in
                if let error = error {
                    print("Error loading preferences after save: \(error.localizedDescription)")
                    return
                }

                do {
                    let configData = try JSONEncoder().encode(config)
                    let options: [String: NSObject] = [
                        "config": configData as NSObject
                    ]

                    print("Starting VPN Tunnel...")
                    try manager.connection.startVPNTunnel(options: options)
                } catch {
                    print("Error starting VPN: \(error.localizedDescription)")
                }
            }
        }
    }

    func disconnect() {
        manager?.connection.stopVPNTunnel()
    }
}
