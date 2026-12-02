import SwiftUI
import SwiftData

@main
struct TerminalEatsApp: App {

    let container: ModelContainer

    init() {
        do {
            container = try ModelContainer(for: Restaurant.self)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
        // Load seed data synchronously on first launch
        let context = container.mainContext
        try? SeedLoader.loadSync(into: context)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(container)
    }
}
