import XCTest
import CoreData
@testable import NovaBudget

final class BudgetViewModelTests: XCTestCase {

    @MainActor
    private func makeViewModel() -> BudgetViewModel {
        let persistence = PersistenceController(inMemory: true)

        return BudgetViewModel(
            context: persistence.container.viewContext
        )
    }

    @MainActor
    @discardableResult
    private func add(
        to viewModel: BudgetViewModel,
        title: String = "Test",
        amount: Decimal = 100,
        type: TransactionType = .expense,
        category: TransactionCategory = .groceries,
        date: Date = Date()
    ) -> Bool {
        viewModel.save(
            title: title,
            amount: amount,
            type: type,
            category: category,
            date: date,
            note: ""
        )
    }

    @MainActor
    func testInitialBalanceIsZero() {
        let vm = makeViewModel()

        XCTAssertEqual(vm.income, 0)
        XCTAssertEqual(vm.expenses, 0)
        XCTAssertEqual(vm.balance, 0)
        XCTAssertTrue(vm.transactions.isEmpty)
    }

    @MainActor
    func testIncomeTotal() {
        let vm = makeViewModel()

        XCTAssertTrue(add(
            to: vm,
            amount: 4200,
            type: .income,
            category: .salary
        ))

        XCTAssertEqual(vm.income, 4200)
        XCTAssertEqual(vm.balance, 4200)
    }

    @MainActor
    func testExpenseTotal() {
        let vm = makeViewModel()

        XCTAssertTrue(add(to: vm, amount: 100))
        XCTAssertTrue(add(to: vm, amount: 50))

        XCTAssertEqual(vm.expenses, 150)
        XCTAssertEqual(vm.balance, -150)
    }

    @MainActor
    func testBalanceCalculation() {
        let vm = makeViewModel()

        XCTAssertTrue(add(
            to: vm,
            amount: 4200,
            type: .income,
            category: .salary
        ))

        XCTAssertTrue(add(to: vm, amount: 1500))

        XCTAssertEqual(vm.balance, 2700)
    }

    @MainActor
    func testMonthlyFiltering() throws {
        let vm = makeViewModel()

        let currentMonth = try XCTUnwrap(
            Calendar.current.dateInterval(
                of: .month,
                for: Date()
            )?.start
        )

        let previousMonth = try XCTUnwrap(
            Calendar.current.date(
                byAdding: .month,
                value: -1,
                to: currentMonth
            )
        )

        vm.selectedMonth = currentMonth

        XCTAssertTrue(add(
            to: vm,
            amount: 100,
            date: currentMonth
        ))

        XCTAssertTrue(add(
            to: vm,
            amount: 500,
            date: previousMonth
        ))

        XCTAssertEqual(vm.transactions.count, 2)
        XCTAssertEqual(vm.monthlyTransactions.count, 1)
        XCTAssertEqual(vm.expenses, 100)

        vm.selectedMonth = previousMonth

        XCTAssertEqual(vm.expenses, 500)
    }

    @MainActor
    func testInvalidTransactionReturnsError() {
        let vm = makeViewModel()

        XCTAssertFalse(add(to: vm, title: ""))
        XCTAssertNotNil(vm.errorMessage)
        XCTAssertTrue(vm.transactions.isEmpty)
    }

    @MainActor
    func testValidSaveClearsPreviousError() {
        let vm = makeViewModel()

        XCTAssertFalse(add(to: vm, amount: -10))
        XCTAssertNotNil(vm.errorMessage)

        XCTAssertTrue(add(to: vm, amount: 100))
        XCTAssertNil(vm.errorMessage)
    }

    @MainActor
    func testDeleteUpdatesBalance() throws {
        let vm = makeViewModel()

        XCTAssertTrue(add(to: vm, amount: 100))

        let item = try XCTUnwrap(vm.transactions.first)

        vm.delete(item)

        XCTAssertEqual(vm.balance, 0)
        XCTAssertTrue(vm.transactions.isEmpty)
    }

    @MainActor
    func testUpdateRecalculatesBalance() throws {
        let vm = makeViewModel()

        XCTAssertTrue(add(to: vm, amount: 100))

        let item = try XCTUnwrap(vm.transactions.first)

        XCTAssertTrue(vm.save(
            transaction: item,
            title: "Updated",
            amount: 250,
            type: .expense,
            category: .groceries,
            date: Date(),
            note: ""
        ))

        XCTAssertEqual(vm.transactions.count, 1)
        XCTAssertEqual(vm.balance, -250)
    }
}
