import Foundation
import ServiceManagement
import SwiftUI

class ProxyViewModel: ObservableObject {
    @Published var config: ProxyConfig
    @Published var isRunning = false
    @Published var logEntries: [LogEntry] = []
    @Published var errorMessage: String?
    @Published var basicPassword: String = ""

    private let configManager = ConfigManager()
    private let processManager = ProxyProcessManager()
    private let keychain = KeychainManager()

    init() {
        config = configManager.load()
        basicPassword = keychain.load(account: .basicPassword) ?? ""

        processManager.onLogEntry = { [weak self] entry in
            self?.logEntries.append(entry)
        }

        processManager.onProcessTerminated = { [weak self] (status: Int32, stderrOutput: String?) in
            self?.isRunning = false
            if status != 0 && status != 15 { // 15 = SIGTERM
                if let stderr = stderrOutput, !stderr.isEmpty {
                    self?.errorMessage = stderr
                } else {
                    self?.errorMessage = "Proxy process exited with status \(status)"
                }
            }
        }
    }

    func startProxy() {
        configManager.save(config)
        keychain.save(password: basicPassword, for: .basicPassword)
        logEntries = []
        errorMessage = nil

        do {
            let cmd = try processManager.start(config: config, basicPassword: basicPassword)
            NSLog("Starting proxy: %@", cmd)
            isRunning = true
        } catch {
            errorMessage = error.localizedDescription
            isRunning = false
        }
    }

    func updateLoginItem() {
        configManager.save(config)
        do {
            if config.autostart {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            NSLog("Failed to update login item: %@", error.localizedDescription)
        }
    }

    func stopProxy() {
        processManager.stop()
        isRunning = false
        logEntries = []
        NSLog("Proxy stopped")
    }
}
