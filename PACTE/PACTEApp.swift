import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate {
    var viewModel: ProxyViewModel?
    private var signalSource: DispatchSourceSignal?

    func applicationDidFinishLaunching(_ notification: Notification) {
        signal(SIGTERM, SIG_IGN)
        let source = DispatchSource.makeSignalSource(signal: SIGTERM, queue: .main)
        source.setEventHandler { [weak self] in
            self?.viewModel?.stopProxy()
            NSApplication.shared.terminate(nil)
        }
        source.resume()
        signalSource = source
    }

    func applicationWillTerminate(_ notification: Notification) {
        viewModel?.stopProxy()
    }
}

@main
struct PACTEApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var viewModel = ProxyViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView(viewModel: viewModel)
                .onAppear {
                    appDelegate.viewModel = viewModel
                    if viewModel.config.autostart {
                        viewModel.startProxy()
                    }
                }
        }
        .windowResizability(.contentSize)
    }
}
