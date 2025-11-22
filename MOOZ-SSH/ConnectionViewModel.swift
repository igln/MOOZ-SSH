import Combine
import Foundation

class ConnectionViewModel: ObservableObject {
    @Published var host: String = ""
    @Published var port: String = "22"
    @Published var username: String = ""
    @Published var authType: SSHConfig.AuthType = .password
    @Published var password: String = ""
    @Published var privateKey: String = ""

    @Published var isConnected: Bool = false

    private var cancellables = Set<AnyCancellable>()

    init() {
        VPNManager.shared.$isConnected
            .receive(on: RunLoop.main)
            .assign(to: \.isConnected, on: self)
            .store(in: &cancellables)
    }

    func toggleConnection() {
        if isConnected {
            VPNManager.shared.disconnect()
        } else {
            let config = SSHConfig(
                host: host,
                port: port,
                username: username,
                authType: authType,
                password: authType == .password ? password : nil,
                privateKey: authType == .privateKey ? privateKey : nil
            )
            VPNManager.shared.connect(config: config)
        }
    }
}
