import Foundation

enum AuthMode: String, Codable, CaseIterable {
    case none
    case kerberos
    case basic
    case ntlm
}

struct AuthConfig: Codable, Equatable {
    var mode: AuthMode = .none
    var kerberosWait: Int = 30
    var basicLogin: String = ""
    var ntlmDomain: String = ""
    var ntlmUsername: String = ""
}

enum PACSource: String, Codable {
    case url
    case file
    case direct
}

struct ProxyConfig: Codable, Equatable {
    var port: Int = 8079
    var pacSource: PACSource = .url
    var pacURL: String = ""
    var pacFilePath: String = ""
    var directHost: String = ""
    var directPort: Int = 8080
    var listenAddresses: [String] = ["localhost"]
    var auth: AuthConfig = AuthConfig()
    var autostart: Bool = false
}
