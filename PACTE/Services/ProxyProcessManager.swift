import Foundation

class ProxyProcessManager {
    private var process: Process?
    private var outputPipe: Pipe?
    private var errorPipe: Pipe?
    private var readingTask: Task<Void, Never>?

    var onLogEntry: ((LogEntry) -> Void)?
    var onProcessTerminated: ((Int32, String?) -> Void)?

    var isRunning: Bool {
        process?.isRunning ?? false
    }

    func start(config: ProxyConfig, basicPassword: String? = nil) throws -> String {
        let binaryPath = Bundle.main.path(forResource: "alpaca", ofType: nil)
            ?? Bundle.main.bundlePath + "/Contents/Resources/alpaca"

        guard FileManager.default.fileExists(atPath: binaryPath) else {
            throw ProxyProcessError.binaryNotFound(binaryPath)
        }

        killOrphanProcesses(binaryPath: binaryPath)

        let args = buildArguments(from: config, basicPassword: basicPassword)
        let commandLine = redactedCommandLine(args: args, config: config)

        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: binaryPath)
        proc.arguments = args

        let pipe = Pipe()
        let errPipe = Pipe()
        proc.standardOutput = pipe
        proc.standardError = errPipe

        proc.terminationHandler = { [weak self] p in
            let stderrOutput = self?.readAllStderr(from: errPipe)
            DispatchQueue.main.async {
                self?.onProcessTerminated?(p.terminationStatus, stderrOutput)
            }
        }

        try proc.run()

        self.process = proc
        self.outputPipe = pipe
        self.errorPipe = errPipe

        readingTask = Task.detached { [weak self] in
            self?.readOutput(from: pipe)
        }

        return commandLine
    }

    func stop() {
        readingTask?.cancel()
        readingTask = nil

        guard let proc = process, proc.isRunning else {
            process = nil
            outputPipe = nil
            errorPipe = nil
            return
        }

        proc.terminationHandler = nil
        proc.terminate()
        process = nil
        outputPipe = nil
        errorPipe = nil
    }

    private func killOrphanProcesses(binaryPath: String) {
        let pgrepTask = Process()
        pgrepTask.executableURL = URL(fileURLWithPath: "/usr/bin/pgrep")
        pgrepTask.arguments = ["-f", binaryPath]
        let pgrepPipe = Pipe()
        pgrepTask.standardOutput = pgrepPipe
        pgrepTask.standardError = FileHandle.nullDevice

        do {
            try pgrepTask.run()
            pgrepTask.waitUntilExit()
        } catch {
            return
        }

        let output = String(
            data: pgrepPipe.fileHandleForReading.readDataToEndOfFile(),
            encoding: .utf8
        ) ?? ""

        let myPid = ProcessInfo.processInfo.processIdentifier
        let pids = output
            .split(separator: "\n")
            .compactMap { Int32($0.trimmingCharacters(in: .whitespaces)) }
            .filter { $0 != myPid }

        for pid in pids {
            NSLog("Killing orphan alpaca process (PID %d)", pid)
            kill(pid, SIGTERM)
        }

        if !pids.isEmpty {
            // Laisser le temps aux processus de se terminer
            usleep(500_000)
        }
    }

    private func readAllStderr(from pipe: Pipe) -> String? {
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        guard !data.isEmpty else { return nil }
        return String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func buildArguments(from config: ProxyConfig, basicPassword: String? = nil) -> [String] {
        var args: [String] = []
        args += ["-p", "\(config.port)"]
        switch config.pacSource {
        case .url:
            if !config.pacURL.isEmpty {
                args += ["-C", config.pacURL]
            }
        case .file:
            if !config.pacFilePath.isEmpty {
                args += ["-C", URL(fileURLWithPath: config.pacFilePath).absoluteString]
            }
        case .direct:
            if !config.directHost.isEmpty {
                let pacPath = writeDirectPAC(host: config.directHost, port: config.directPort)
                args += ["-C", URL(fileURLWithPath: pacPath).absoluteString]
            }
        }
        for host in config.listenAddresses {
            args += ["-l", host]
        }
        switch config.auth.mode {
        case .kerberos:
            args += ["-k", "-w", "\(config.auth.kerberosWait)"]
        case .basic:
            let login = config.auth.basicLogin
            let password = basicPassword ?? ""
            if !login.isEmpty {
                args += ["-b", "\(login):\(password)"]
            }
        case .ntlm:
            if !config.auth.ntlmDomain.isEmpty {
                args += ["-d", config.auth.ntlmDomain]
            }
            if !config.auth.ntlmUsername.isEmpty {
                args += ["-u", config.auth.ntlmUsername]
            }
        case .none:
            break
        }
        args += ["--json-logs"]
        return args
    }

    private func writeDirectPAC(host: String, port: Int) -> String {
        let appSupport = FileManager.default.urls(
            for: .applicationSupportDirectory, in: .userDomainMask
        ).first!
        let dir = appSupport.appendingPathComponent("PACTE")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let pacURL = dir.appendingPathComponent("direct.pac")
        let content = """
            function FindProxyForURL(url, host) {
                return "PROXY \(host):\(port)";
            }
            """
        try? content.write(to: pacURL, atomically: true, encoding: .utf8)
        return pacURL.path
    }

    private func redactedCommandLine(args: [String], config: ProxyConfig) -> String {
        var redacted = args
        if let idx = redacted.firstIndex(of: "-b"), idx + 1 < redacted.count {
            redacted[idx + 1] = "\(config.auth.basicLogin):****"
        }
        return (["alpaca"] + redacted).map { arg in
            arg.contains(" ") ? "\"\(arg)\"" : arg
        }.joined(separator: " ")
    }

    private func readOutput(from pipe: Pipe) {
        let handle = pipe.fileHandleForReading
        let decoder = JSONDecoder()
        var buffer = Data()

        while !Task.isCancelled {
            let data = handle.availableData
            if data.isEmpty { break }
            buffer.append(data)

            while let newlineIndex = buffer.firstIndex(of: UInt8(ascii: "\n")) {
                let lineData = buffer[buffer.startIndex..<newlineIndex]
                buffer = Data(buffer[(newlineIndex + 1)...])

                if let entry = try? decoder.decode(LogEntry.self, from: lineData) {
                    DispatchQueue.main.async { [weak self] in
                        self?.onLogEntry?(entry)
                    }
                }
            }
        }
    }
}

enum ProxyProcessError: LocalizedError {
    case binaryNotFound(String)

    var errorDescription: String? {
        switch self {
        case .binaryNotFound(let path):
            return "Alpaca binary not found at \(path)"
        }
    }
}
