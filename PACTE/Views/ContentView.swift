import SwiftUI

enum Tab {
    case general
    case logging
    case about
}

struct ContentView: View {
    @ObservedObject var viewModel: ProxyViewModel
    @State private var selectedTab: Tab = .general

    var body: some View {
        TabView(selection: $selectedTab) {
            GeneralTab(viewModel: viewModel)
                .tag(Tab.general)
                .tabItem {
                    Label("General", systemImage: "gear")
                }

            LoggingTab(viewModel: viewModel)
                .tag(Tab.logging)
                .tabItem {
                    Label("Logging", systemImage: "list.bullet.rectangle")
                }

            AboutTab()
                .tag(Tab.about)
                .tabItem {
                    Label("About", systemImage: "info.circle")
                }
        }
        .frame(
            minWidth: 600,
            idealWidth: 600,
            maxWidth: selectedTab == .logging ? .infinity : 600,
            minHeight: 400,
            idealHeight: 400,
            maxHeight: selectedTab == .logging ? .infinity : 400
        )
    }
}

#Preview {
    ContentView(viewModel: ProxyViewModel())
}
