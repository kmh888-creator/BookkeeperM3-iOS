import SwiftUI

@main
struct BookkeeperM3App: App {
    @StateObject private var store = Store()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
        }
    }
}

extension Color {
    static let m3Primary = Color(red: 0.404, green: 0.314, blue: 0.643)
    static let m3PrimaryContainer = Color(red: 0.918, green: 0.871, blue: 1.0)
    static let m3SecondaryContainer = Color(red: 0.910, green: 0.871, blue: 0.969)
    static let m3OnSecondaryContainer = Color(red: 0.114, green: 0.098, blue: 0.169)
    static let m3SurfaceVariant = Color(red: 0.906, green: 0.878, blue: 0.925)
    static let m3OnSurfaceVariant = Color(red: 0.286, green: 0.271, blue: 0.310)
}
