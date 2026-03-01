import Foundation

class KeychainManager {
    private let credentialsURL: URL

    enum Account: String, Codable {
        case basicPassword
    }

    init() {
        let appSupport = FileManager.default.urls(
            for: .applicationSupportDirectory, in: .userDomainMask
        ).first!
        let dir = appSupport.appendingPathComponent("PACTE")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        credentialsURL = dir.appendingPathComponent(".credentials")
    }

    func save(password: String, for account: Account) {
        var store = loadStore()
        if password.isEmpty {
            store.removeValue(forKey: account.rawValue)
        } else {
            store[account.rawValue] = password
        }
        writeStore(store)
    }

    func load(account: Account) -> String? {
        let store = loadStore()
        return store[account.rawValue]
    }

    func delete(account: Account) {
        var store = loadStore()
        store.removeValue(forKey: account.rawValue)
        writeStore(store)
    }

    private func loadStore() -> [String: String] {
        guard let data = try? Data(contentsOf: credentialsURL),
              let store = try? JSONDecoder().decode([String: String].self, from: data) else {
            return [:]
        }
        return store
    }

    private func writeStore(_ store: [String: String]) {
        guard let data = try? JSONEncoder().encode(store) else { return }
        FileManager.default.createFile(
            atPath: credentialsURL.path,
            contents: data,
            attributes: [.posixPermissions: 0o600]
        )
    }
}
