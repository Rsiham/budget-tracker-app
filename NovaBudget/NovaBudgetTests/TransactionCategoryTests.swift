import XCTest
@testable import NovaBudget

final class TransactionCategoryTests: XCTestCase {

    func testIncomeCategoriesCount() {
        XCTAssertEqual(
            TransactionCategory.categories(for: .income).count,
            3
        )
    }

    func testExpenseCategoriesCount() {
        XCTAssertEqual(
            TransactionCategory.categories(for: .expense).count,
            9
        )
    }

    func testIncomeCategoriesHaveCorrectType() {
        XCTAssertTrue(
            TransactionCategory.categories(for: .income)
                .allSatisfy { $0.type == .income }
        )
    }

    func testExpenseCategoriesHaveCorrectType() {
        XCTAssertTrue(
            TransactionCategory.categories(for: .expense)
                .allSatisfy { $0.type == .expense }
        )
    }

    func testAllCategoriesHaveTitleAndIcon() {
        for category in TransactionCategory.allCases {
            XCTAssertFalse(category.title.isEmpty)
            XCTAssertFalse(category.icon.isEmpty)
        }
    }

    func testCategoryIdentifiersAreUnique() {
        let ids = TransactionCategory.allCases.map(\.id)

        XCTAssertEqual(Set(ids).count, ids.count)
    }

    func testTransactionTypes() {
        XCTAssertEqual(TransactionType.allCases.count, 2)
        XCTAssertEqual(TransactionType.income.title, "Income")
        XCTAssertEqual(TransactionType.expense.title, "Expense")
    }
}
