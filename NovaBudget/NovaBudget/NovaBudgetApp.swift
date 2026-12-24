import SwiftUI

@main
struct NovaBudgetApp: App {
    let persistenceController: PersistenceController

    @MainActor
    init() {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("--demo") {
            let demo = PersistenceController(inMemory: true)

            do {
                try DemoData.seed(
                    context: demo.container.viewContext
                )
            } catch {
                fatalError("Demo initialization failed: \(error)")
            }

            persistenceController = demo
            return
        }
        #endif

        persistenceController = PersistenceController.shared
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(
                    \.managedObjectContext,
                    persistenceController.container.viewContext
                )
        }
    }
}
