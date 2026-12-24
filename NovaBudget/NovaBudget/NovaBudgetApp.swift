//
//  NovaBudgetApp.swift
//  NovaBudget
//
//  Created by User on 12/24/26.
//

import SwiftUI

@main
struct NovaBudgetApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
