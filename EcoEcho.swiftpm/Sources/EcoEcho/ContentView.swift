import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var viewModel: HabitatViewModel
    @AppStorage("hasSeenWelcome") private var hasSeenWelcome = false

    var body: some View {
        TabView(selection: $viewModel.selectedTab) {
            ScanView()
                .tag(HabitatViewModel.AppTab.scan)
                .tabItem {
                    Label("Scan", systemImage: "camera.viewfinder")
                }

            SimulateView()
                .tag(HabitatViewModel.AppTab.simulate)
                .tabItem {
                    Label("Simulate", systemImage: "slider.horizontal.3")
                }

            LearnView()
                .tag(HabitatViewModel.AppTab.learn)
                .tabItem {
                    Label("Learn", systemImage: "book.closed")
                }
        }
        .tint(.green)
        .accessibilityLabel("Main tabs")
        .accessibilityHint("Switch between Scan, Simulate, and Learn screens.")
        .overlay {
            if !hasSeenWelcome {
                WelcomeOverlay(hasSeenWelcome: $hasSeenWelcome)
                .transition(.opacity)
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(HabitatViewModel())
}
