import Foundation
import CoreData

enum TransactionError: LocalizedError {
    case invalidTitle
    case invalidAmount
    case invalidCategory

    var errorDescription: String? {
        switch self {
        case .invalidTitle:
            return "Please enter a title."
        case .invalidAmount:
            return "Please enter a valid positive amount."
        case .invalidCategory:
            return "Please select a valid category."
        }
    }
}

@MainActor
final class TransactionRepository {
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    func fetchAll() throws -> [BudgetTransaction] {
        let request = NSFetchRequest<BudgetTransaction>(
            entityName: "BudgetTransaction"
        )

        request.sortDescriptors = [
            NSSortDescriptor(key: "date", ascending: false),
            NSSortDescriptor(key: "createdAt", ascending: false)
        ]

        return try context.fetch(request)
    }

    func save(
        transaction: BudgetTransaction? = nil,
        title: String,
        amount: Decimal,
        type: TransactionType,
        category: TransactionCategory,
        date: Date,
        note: String
    ) throws {
        let cleanTitle = title.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !cleanTitle.isEmpty else {
            throw TransactionError.invalidTitle
        }

        guard !amount.isNaN, amount > 0 else {
            throw TransactionError.invalidAmount
        }

        guard category.type == type else {
            throw TransactionError.invalidCategory
        }

        let item: BudgetTransaction

        if let transaction {
            item = transaction
        } else {
            item = NSEntityDescription.insertNewObject(
                forEntityName: "BudgetTransaction",
                into: context
            ) as! BudgetTransaction
        }

        if transaction == nil {
            item.id = UUID()
            item.createdAt = Date()
        }

        item.title = cleanTitle
        item.amount = NSDecimalNumber(decimal: amount)
        item.type = type.rawValue
        item.category = category.rawValue
        item.date = date
        item.note = note.trimmingCharacters(in: .whitespacesAndNewlines)

        try persist()
    }

    func delete(_ transaction: BudgetTransaction) throws {
        context.delete(transaction)
        try persist()
    }

    private func persist() throws {
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }
}
