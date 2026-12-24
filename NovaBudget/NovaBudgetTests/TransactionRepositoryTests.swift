import XCTest
import CoreData
@testable import NovaBudget

final class TransactionRepositoryTests: XCTestCase {

    @MainActor
    private func makeRepository() -> TransactionRepository {
        let persistence = PersistenceController(inMemory: true)

        return TransactionRepository(
            context: persistence.container.viewContext
        )
    }

    @MainActor
    private func addTransaction(
        to repository: TransactionRepository,
        title: String = "Groceries",
        amount: Decimal = 100,
        type: TransactionType = .expense,
        category: TransactionCategory = .groceries,
        date: Date = Date(),
        note: String = ""
    ) throws {
        try repository.save(
            title: title,
            amount: amount,
            type: type,
            category: category,
            date: date,
            note: note
        )
    }

    @MainActor
    func testEmptyRepository() throws {
        let repository = makeRepository()

        XCTAssertTrue(try repository.fetchAll().isEmpty)
    }

    @MainActor
    func testCreateExpense() throws {
        let repository = makeRepository()

        try addTransaction(to: repository)

        let items = try repository.fetchAll()

        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items.first?.title, "Groceries")
        XCTAssertEqual(items.first?.amount?.decimalValue, Decimal(100))
        XCTAssertEqual(items.first?.type, "expense")
        XCTAssertEqual(items.first?.category, "groceries")
        XCTAssertNotNil(items.first?.id)
        XCTAssertNotNil(items.first?.createdAt)
    }

    @MainActor
    func testCreateIncome() throws {
        let repository = makeRepository()

        try addTransaction(
            to: repository,
            title: "Salary",
            amount: 4200,
            type: .income,
            category: .salary
        )

        let item = try XCTUnwrap(repository.fetchAll().first)

        XCTAssertEqual(item.type, "income")
        XCTAssertEqual(item.amount?.decimalValue, Decimal(4200))
    }

    @MainActor
    func testUpdateTransaction() throws {
        let repository = makeRepository()

        try addTransaction(to: repository)

        let item = try XCTUnwrap(repository.fetchAll().first)
        let originalID = item.id

        try repository.save(
            transaction: item,
            title: "Updated groceries",
            amount: 150,
            type: .expense,
            category: .groceries,
            date: Date(),
            note: "Updated"
        )

        let items = try repository.fetchAll()

        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items.first?.id, originalID)
        XCTAssertEqual(items.first?.title, "Updated groceries")
        XCTAssertEqual(items.first?.amount?.decimalValue, Decimal(150))
    }

    @MainActor
    func testDeleteTransaction() throws {
        let repository = makeRepository()

        try addTransaction(to: repository)

        let item = try XCTUnwrap(repository.fetchAll().first)

        try repository.delete(item)

        XCTAssertTrue(try repository.fetchAll().isEmpty)
    }

    @MainActor
    func testRejectEmptyTitle() throws {
        let repository = makeRepository()

        XCTAssertThrowsError(
            try addTransaction(to: repository, title: "   ")
        ) { error in
            XCTAssertEqual(
                error as? TransactionError,
                .invalidTitle
            )
        }

        XCTAssertTrue(try repository.fetchAll().isEmpty)
    }

    @MainActor
    func testRejectZeroAmount() throws {
        let repository = makeRepository()

        XCTAssertThrowsError(
            try addTransaction(to: repository, amount: 0)
        ) { error in
            XCTAssertEqual(
                error as? TransactionError,
                .invalidAmount
            )
        }
    }

    @MainActor
    func testRejectNegativeAmount() throws {
        let repository = makeRepository()

        XCTAssertThrowsError(
            try addTransaction(to: repository, amount: -50)
        ) { error in
            XCTAssertEqual(
                error as? TransactionError,
                .invalidAmount
            )
        }
    }

    @MainActor
    func testRejectInvalidCategory() throws {
        let repository = makeRepository()

        XCTAssertThrowsError(
            try addTransaction(
                to: repository,
                type: .income,
                category: .groceries
            )
        ) { error in
            XCTAssertEqual(
                error as? TransactionError,
                .invalidCategory
            )
        }
    }

    @MainActor
    func testTrimTitleAndNote() throws {
        let repository = makeRepository()

        try addTransaction(
            to: repository,
            title: "  Groceries  ",
            note: "  Weekly shopping  "
        )

        let item = try XCTUnwrap(repository.fetchAll().first)

        XCTAssertEqual(item.title, "Groceries")
        XCTAssertEqual(item.note, "Weekly shopping")
    }

    @MainActor
    func testTransactionsSortedByDate() throws {
        let repository = makeRepository()

        let older = Date(timeIntervalSince1970: 1000)
        let newer = Date(timeIntervalSince1970: 2000)

        try addTransaction(
            to: repository,
            title: "Older",
            date: older
        )

        try addTransaction(
            to: repository,
            title: "Newer",
            date: newer
        )

        let items = try repository.fetchAll()

        XCTAssertEqual(items.map { $0.title ?? "" }, ["Newer", "Older"])
    }

    @MainActor
    func testDecimalAmountPrecision() throws {
        let repository = makeRepository()

        let amount = try XCTUnwrap(Decimal(string: "85.50"))

        try addTransaction(to: repository, amount: amount)

        let item = try XCTUnwrap(repository.fetchAll().first)

        XCTAssertEqual(item.amount?.decimalValue, amount)
    }
}
