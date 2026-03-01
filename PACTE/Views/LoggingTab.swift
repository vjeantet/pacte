import SwiftUI

struct LoggingTab: View {
    @ObservedObject var viewModel: ProxyViewModel

    var body: some View {
        VStack {
            if viewModel.logEntries.isEmpty {
                ContentUnavailableView(
                    "No Logs",
                    systemImage: "doc.text",
                    description: Text(
                        viewModel.isRunning
                            ? "Waiting for requests..."
                            : "Start the proxy to see logs."
                    )
                )
            } else {
                Table(viewModel.logEntries) {
                    TableColumn("#") { entry in
                        Text("\(entry.id)")
                            .monospacedDigit()
                    }
                    .width(min: 40, ideal: 50, max: 70)

                    TableColumn("Result") { entry in
                        Text("\(entry.status)")
                            .monospacedDigit()
                            .foregroundColor(statusColor(entry.status))
                    }
                    .width(min: 50, ideal: 60, max: 80)

                    TableColumn("Request") { entry in
                        Text("\(entry.method) \(entry.url)")
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                    .width(min: 200, ideal: 400)

                    TableColumn("Parent Proxy") { entry in
                        Text(entry.parentProxy.isEmpty ? "-" : entry.parentProxy)
                            .foregroundColor(.secondary)
                    }
                    .width(min: 100, ideal: 150)
                }
            }
        }
        .padding()
    }

    private func statusColor(_ status: Int) -> Color {
        switch status {
        case 200..<300: return .green
        case 300..<400: return .orange
        case 400..<600: return .red
        default: return .primary
        }
    }
}

#Preview("Empty") {
    LoggingTab(viewModel: ProxyViewModel())
        .frame(width: 800, height: 400)
}

#Preview("With entries") {
    LoggingTab(viewModel: {
        let vm = ProxyViewModel()
        vm.logEntries = [
            LogEntry(id: 1, timestamp: "2026-03-01T10:00:00Z", status: 200, method: "GET", url: "https://example.com/api/data", parentProxy: "proxy.corp:8080"),
            LogEntry(id: 2, timestamp: "2026-03-01T10:00:01Z", status: 302, method: "GET", url: "https://example.com/redirect", parentProxy: "proxy.corp:8080"),
            LogEntry(id: 3, timestamp: "2026-03-01T10:00:02Z", status: 404, method: "POST", url: "https://example.com/missing", parentProxy: ""),
            LogEntry(id: 4, timestamp: "2026-03-01T10:00:03Z", status: 500, method: "PUT", url: "https://example.com/error", parentProxy: "proxy.corp:8080"),
        ]
        return vm
    }())
    .frame(width: 800, height: 400)
}
