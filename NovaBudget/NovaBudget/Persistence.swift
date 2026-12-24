import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    @MainActor
    static let preview = PersistenceController(inMemory: true)

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "NovaBudget")

        if inMemory {
            container.persistentStoreDescriptions.first?.type =
                NSInMemoryStoreType
        }

        container.loadPersistentStores { _, error in
            if let error {
                fatalError("Core Data initialization failed: \(error)")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
    }
}
