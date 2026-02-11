import SwiftUI

@main
struct EcoEchoApp: App {
    @StateObject private var viewModel = HabitatViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
        }
    }
}
