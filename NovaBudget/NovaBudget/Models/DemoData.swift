#if DEBUG
import Foundation
import CoreData

@MainActor
enum DemoData {

    static func seed(
        context: NSManagedObjectContext
    ) throws {
        let repository = TransactionRepository(context: context)

        guard try repository.fetchAll().isEmpty else {
            return
        }

        let transactions: [
            (String, Decimal, TransactionType, TransactionCategory)
        ] = [
            ("Monthly salary", 4200, .income, .salary),
            ("Freelance project", 650, .income, .freelance),
            ("Apartment rent", 1250, .expense, .housing),
            ("Weekly groceries", 185.50, .expense, .groceries),
            ("Metro pass", 104.50, .expense, .transport),
            ("Internet & phone", 95, .expense, .bills),
            ("Winter shopping", 120, .expense, .shopping),
            ("Online course", 79, .expense, .education),
            ("Restaurant", 65, .expense, .entertainment)
        ]

        let calendar = Calendar.current
        let today = Date()
        let day = calendar.component(.day, from: today)

        for (index, item) in transactions.enumerated() {
            let offset = min(
                transactions.count - 1 - index,
                day - 1
            )

            let date = calendar.date(
                byAdding: .day,
                value: -offset,
                to: today
            ) ?? today

            try repository.save(
                title: item.0,
                amount: item.1,
                type: item.2,
                category: item.3,
                date: date,
                note: "Fictional demo transaction"
            )
        }
    }
}
#endif
