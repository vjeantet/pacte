import SwiftUI

struct AboutTab: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // App identity
                VStack(spacing: 6) {
                    if let icon = NSImage(named: NSImage.applicationIconName) {
                        Image(nsImage: icon)
                            .resizable()
                            .frame(width: 64, height: 64)
                    }
                    Text("PACTE")
                        .font(.title2)
                        .fontWeight(.bold)
                    Text("Proxy Auto-Config Traffic Engine")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("Version \(appVersion)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 8)

                Divider()

                // Open-source components
                VStack(alignment: .leading, spacing: 12) {
                    Text("Open-Source Components")
                        .font(.headline)

                    ComponentRow(
                        name: "Alpaca",
                        description: "Local HTTP proxy with PAC, NTLM and Kerberos support",
                        license: "Apache 2.0",
                        url: "https://github.com/samuong/alpaca"
                    )
                    ComponentRow(
                        name: "otto",
                        description: "JavaScript VM for PAC file execution",
                        license: "MIT",
                        url: "https://github.com/robertkrimen/otto"
                    )
                    ComponentRow(
                        name: "go-ntlmssp",
                        description: "NTLM/Negotiate authentication",
                        license: "MIT",
                        url: "https://github.com/samuong/go-ntlmssp"
                    )
                    ComponentRow(
                        name: "go-keychain",
                        description: "macOS Keychain access",
                        license: "BSD 3-Clause",
                        url: "https://github.com/keybase/go-keychain"
                    )
                    ComponentRow(
                        name: "go-keyring",
                        description: "Cross-platform keyring access",
                        license: "MIT",
                        url: "https://github.com/zalando/go-keyring"
                    )
                    ComponentRow(
                        name: "glob",
                        description: "Glob pattern matching",
                        license: "MIT",
                        url: "https://github.com/gobwas/glob"
                    )
                }

                Divider()

                Text("Licensed under the Apache License 2.0")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
        }
    }

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }
}

private struct ComponentRow: View {
    let name: String
    let description: String
    let license: String
    let url: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(name)
                    .fontWeight(.medium)
                Text("- \(license)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Button("Source") {
                    if let link = URL(string: url) {
                        NSWorkspace.shared.open(link)
                    }
                }
                .buttonStyle(.link)
                .font(.caption)
            }
            Text(description)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}
