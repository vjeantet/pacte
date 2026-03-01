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
                        url: "https://github.com/vjeantet/alpaca"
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

#Preview {
    AboutTab()
        .frame(width: 600, height: 400)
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
