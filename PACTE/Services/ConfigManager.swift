import Foundation

class ConfigManager {
    private let configURL: URL
    private let keychain = KeychainManager()

    init() {
        let appSupport = FileManager.default.urls(
            for: .applicationSupportDirectory, in: .userDomainMask
        ).first!
        let dir = appSupport.appendingPathComponent("PACTE")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        configURL = dir.appendingPathComponent("config.json")
    }

    func load() -> ProxyConfig {
        guard let data = try? Data(contentsOf: configURL) else {
            return ProxyConfig()
        }
        migrateBasicCredentials(data: data)
        guard let config = try? JSONDecoder().decode(ProxyConfig.self, from: Data(contentsOf: configURL)) else {
            return ProxyConfig()
        }
        return config
    }

    func save(_ config: ProxyConfig) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(config) else { return }
        try? data.write(to: configURL, options: .atomic)
    }

    private func migrateBasicCredentials(data: Data) {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              var auth = json["auth"] as? [String: Any],
              let creds = auth["basicCredentials"] as? String,
              !creds.isEmpty else {
            return
        }
        let parts = creds.split(separator: ":", maxSplits: 1)
        let login = String(parts.first ?? "")
        let password = parts.count > 1 ? String(parts[1]) : ""

        keychain.save(password: password, for: .basicPassword)

        auth.removeValue(forKey: "basicCredentials")
        auth["basicLogin"] = login
        var updated = json
        updated["auth"] = auth
        if let newData = try? JSONSerialization.data(
            withJSONObject: updated, options: [.prettyPrinted, .sortedKeys]
        ) {
            try? newData.write(to: configURL, options: .atomic)
        }
    }
}
