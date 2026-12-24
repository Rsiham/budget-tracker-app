import SwiftUI
import CoreData

struct ContentView: View {
    @Environment(\.managedObjectContext) private var context

    var body: some View {
        BudgetRootView(context: context)
    }
}

struct BudgetRootView: View {
    @StateObject private var viewModel: BudgetViewModel

    init(context: NSManagedObjectContext) {
        _viewModel = StateObject(
            wrappedValue: BudgetViewModel(context: context)
        )
    }

    var body: some View {
        TabView {
            NavigationStack {
                DashboardView(viewModel: viewModel)
            }
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }

            NavigationStack {
                TransactionsView(viewModel: viewModel)
            }
            .tabItem {
                Label("Transactions", systemImage: "list.bullet")
            }

            NavigationStack {
                StatisticsView(viewModel: viewModel)
            }
            .tabItem {
                Label("Statistics", systemImage: "chart.pie.fill")
            }

            NavigationStack {
                ContentUnavailableView(
                    "Settings",
                    systemImage: "gearshape"
                )
                .navigationTitle("Settings")
            }
            .tabItem {
                Label("Settings", systemImage: "gearshape")
            }
        }
        .tint(BudgetTheme.primary)
    }
}

#Preview {
    ContentView()
        .environment(
            \.managedObjectContext,
            PersistenceController.preview.container.viewContext
        )
}
