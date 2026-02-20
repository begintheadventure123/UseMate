import SwiftUI

@main
struct UsageAwarenessAppApp: App {
    @StateObject private var homeViewModel = HomeViewModel()

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                InputView(homeViewModel: homeViewModel)
            }
        }
    }
}
