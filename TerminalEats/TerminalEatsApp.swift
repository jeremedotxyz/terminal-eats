import SwiftUI
import SwiftData

@main
struct TerminalEatsApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Restaurant.self)
    }
}
