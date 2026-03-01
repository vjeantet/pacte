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
