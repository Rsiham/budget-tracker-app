import Foundation
import Combine
import CoreData

@MainActor
final class BudgetViewModel: ObservableObject {
    @Published private(set) var transactions: [BudgetTransaction] = []
    @Published var selectedMonth = Date()
    @Published var errorMessage: String?

    private let repository: TransactionRepository

    init(context: NSManagedObjectContext) {
        repository = TransactionRepository(context: context)
        loadTransactions()
    }

    var monthlyTransactions: [BudgetTransaction] {
        transactions.filter {
            guard let date = $0.date else { return false }

            return Calendar.current.isDate(
                date,
                equalTo: selectedMonth,
                toGranularity: .month
            )
        }
    }

    var income: Decimal {
        total(for: .income)
    }

    var expenses: Decimal {
        total(for: .expense)
    }

    var balance: Decimal {
        income - expenses
    }

    private func total(for type: TransactionType) -> Decimal {
        monthlyTransactions
            .filter { $0.type == type.rawValue }
            .reduce(Decimal.zero) {
                $0 + ($1.amount?.decimalValue ?? .zero)
            }
    }

    func loadTransactions() {
        do {
            transactions = try repository.fetchAll()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    @discardableResult
    func save(
        transaction: BudgetTransaction? = nil,
        title: String,
        amount: Decimal,
        type: TransactionType,
        category: TransactionCategory,
        date: Date,
        note: String
    ) -> Bool {
        errorMessage = nil

        do {
            try repository.save(
                transaction: transaction,
                title: title,
                amount: amount,
                type: type,
                category: category,
                date: date,
                note: note
            )

            loadTransactions()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func delete(_ transaction: BudgetTransaction) {
        do {
            try repository.delete(transaction)
            loadTransactions()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
