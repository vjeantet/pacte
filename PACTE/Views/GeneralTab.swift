import SwiftUI
import UniformTypeIdentifiers

struct GeneralTab: View {
    @ObservedObject var viewModel: ProxyViewModel

    private let labelWidth: CGFloat = 100
    private let plainNumber: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .none
        f.usesGroupingSeparator = false
        return f
    }()

    var body: some View {
        ScrollView {
            
            VStack(spacing: 16) {
                VStack(spacing: 4) {
                    HStack {
                        Circle()
                            .fill(viewModel.isRunning ? .green : .red)
                            .frame(width: 8, height: 8)
                            .frame(width: 14)
                        Text(viewModel.isRunning ? "Running" : "Not Running")
                            .foregroundColor(.secondary)

                        Spacer()

                        Text("Port:")
                        TextField("Port", value: $viewModel.config.port, formatter: plainNumber)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 54)
                            .disabled(viewModel.isRunning)

                        Button(viewModel.isRunning ? "Stop" : "Start") {
                            if viewModel.isRunning {
                                viewModel.stopProxy()
                            } else {
                                viewModel.startProxy()
                            }
                        }
                    }
                    HStack {
                        Toggle("Autostart with session", isOn: $viewModel.config.autostart)
                            .toggleStyle(.checkbox)
                            .onChange(of: viewModel.config.autostart) { _ in
                                viewModel.updateLoginItem()
                            }
                        Spacer()
                    }
                }

            // Forward requests through remote proxy
            GroupBox("Forward requests through remote proxy") {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .top) {
                        Picker("", selection: $viewModel.config.pacSource) {
                            Text("Proxy Auto-Configuration (PAC) - URL").tag(PACSource.url)
                            Text("Proxy Auto-Configuration (PAC) - File").tag(PACSource.file)
                            Text("Host address and port").tag(PACSource.direct)
                        }
                        .pickerStyle(.radioGroup)
                        .labelsHidden()
                        .disabled(viewModel.isRunning)

                        Spacer()

                        Button("Show PAC example") {
                            openPACExample()
                        }
                        .buttonStyle(.link)
                        .font(.caption)
                    }

                    switch viewModel.config.pacSource {
                    case .url:
                        HStack {
                            Text("URL:")
                                .frame(width: labelWidth, alignment: .trailing)
                            TextField("http://...", text: $viewModel.config.pacURL)
                                .textFieldStyle(.roundedBorder)
                                .disabled(viewModel.isRunning)
                        }
                    case .file:
                        HStack {
                            Text("File:")
                                .frame(width: labelWidth, alignment: .trailing)
                            TextField("", text: $viewModel.config.pacFilePath)
                                .textFieldStyle(.roundedBorder)
                                .disabled(true)
                            Button("Browse...") {
                                choosePACFile()
                            }
                            .disabled(viewModel.isRunning)
                        }
                    case .direct:
                        HStack {
                            Text("Address:")
                                .frame(width: labelWidth, alignment: .trailing)
                            TextField("proxy.example.com", text: $viewModel.config.directHost)
                                .textFieldStyle(.roundedBorder)
                                .disabled(viewModel.isRunning)
                            Text("Port:")
                            TextField("8080", value: $viewModel.config.directPort, formatter: plainNumber)
                                .textFieldStyle(.roundedBorder)
                                .frame(width: 80)
                                .disabled(viewModel.isRunning)
                        }
                    }
                }
                .padding(.vertical, 4)
            }

            // Authentication
            GroupBox("Authentication") {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Mode:")
                                .frame(width: labelWidth, alignment: .trailing)
                            Picker("", selection: $viewModel.config.auth.mode) {
                                ForEach(AuthMode.allCases, id: \.self) { mode in
                                    Text(mode.rawValue.capitalized).tag(mode)
                                }
                            }
                            .labelsHidden()
                            .fixedSize()
                            .disabled(viewModel.isRunning)
                            Spacer()
                        }

                        switch viewModel.config.auth.mode {
                        case .kerberos:
                            HStack {
                                Text("Ticket wait (s):")
                                    .frame(width: labelWidth, alignment: .trailing)
                                TextField(
                                    "30",
                                    value: $viewModel.config.auth.kerberosWait,
                                    formatter: plainNumber
                                )
                                .textFieldStyle(.roundedBorder)
                                .frame(width: 80)
                                .disabled(viewModel.isRunning)
                                Spacer()
                            }
                        case .basic:
                            HStack {
                                Text("Username:")
                                    .frame(width: labelWidth, alignment: .trailing)
                                TextField("login", text: $viewModel.config.auth.basicLogin)
                                    .textFieldStyle(.roundedBorder)
                                    .disabled(viewModel.isRunning)
                            }
                            HStack {
                                Text("Password:")
                                    .frame(width: labelWidth, alignment: .trailing)
                                SecureField("password", text: $viewModel.basicPassword)
                                    .textFieldStyle(.roundedBorder)
                                    .disabled(viewModel.isRunning)
                            }
                        case .ntlm:
                            HStack {
                                Text("Domain:")
                                    .frame(width: labelWidth, alignment: .trailing)
                                TextField("DOMAIN", text: $viewModel.config.auth.ntlmDomain)
                                    .textFieldStyle(.roundedBorder)
                                    .disabled(viewModel.isRunning)
                            }
                            HStack {
                                Text("Username:")
                                    .frame(width: labelWidth, alignment: .trailing)
                                TextField("user", text: $viewModel.config.auth.ntlmUsername)
                                    .textFieldStyle(.roundedBorder)
                                    .disabled(viewModel.isRunning)
                            }
                        case .none:
                            EmptyView()
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 4)
                }

            Spacer()

            if let error = viewModel.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding()
        }
        .onChange(of: viewModel.config.pacSource) { newValue in
            if newValue == .direct {
                viewModel.config.auth.mode = .basic
            }
        }
    }

    private func openPACExample() {
        guard let url = Bundle.main.url(forResource: "example.pac", withExtension: "txt") else {
            return
        }
        NSWorkspace.shared.open(url)
    }

    private func choosePACFile() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.data]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.message = "Select a PAC file"
        if panel.runModal() == .OK, let url = panel.url {
            viewModel.config.pacFilePath = url.path
        }
    }
}

#Preview {
    GeneralTab(viewModel: ProxyViewModel())
        .frame(width: 600, height: 400)
}
