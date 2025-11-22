import Foundation

public struct SSHConfig: Codable {
    public var host: String
    public var port: String
    public var username: String
    public var authType: AuthType
    public var password: String?
    public var privateKey: String?

    public enum AuthType: String, Codable, CaseIterable, Identifiable {
        case password
        case privateKey

        public var id: String { self.rawValue }
    }

    public init(
        host: String, port: String, username: String, authType: AuthType, password: String? = nil,
        privateKey: String? = nil
    ) {
        self.host = host
        self.port = port
        self.username = username
        self.authType = authType
        self.password = password
        self.privateKey = privateKey
    }
}
