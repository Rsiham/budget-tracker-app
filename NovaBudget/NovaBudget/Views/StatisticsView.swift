import SwiftUI
import Charts

struct StatisticsView: View {
    @ObservedObject var viewModel: BudgetViewModel

    private struct CategoryTotal: Identifiable {
        let category: TransactionCategory
        let amount: Decimal

        var id: String { category.rawValue }

        var chartValue: Double {
            NSDecimalNumber(decimal: amount).doubleValue
        }
    }

    private var categoryTotals: [CategoryTotal] {
        TransactionCategory.categories(for: .expense)
            .map { category in
                let amount = viewModel.monthlyTransactions
                    .filter {
                        $0.type == TransactionType.expense.rawValue &&
                        $0.category == category.rawValue
                    }
                    .reduce(Decimal.zero) {
                        $0 + ($1.amount?.decimalValue ?? 0)
                    }

                return CategoryTotal(
                    category: category,
                    amount: amount
                )
            }
            .filter { $0.amount > 0 }
            .sorted { $0.amount > $1.amount }
    }

    private let palette: [Color] = [
        BudgetTheme.primary,
        .purple,
        .indigo,
        .blue,
        .teal,
        .mint,
        .orange,
        .pink,
        .brown
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                monthSelector

                if viewModel.monthlyTransactions.isEmpty {
                    ContentUnavailableView(
                        "No statistics yet",
                        systemImage: "chart.pie",
                        description: Text(
                            "Add transactions to see your monthly statistics."
                        )
                    )
                } else {
                    summaryCards
                    comparisonChart
                    categoryChart
                }
            }
            .padding()
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("Statistics")
    }

    private var monthSelector: some View {
        HStack {
            Button {
                changeMonth(by: -1)
            } label: {
                Image(systemName: "chevron.left")
            }
            .accessibilityLabel("Previous month")

            Spacer()

            Text(
                viewModel.selectedMonth.formatted(
                    .dateTime.month(.wide).year()
                )
            )
            .font(.headline)

            Spacer()

            Button {
                changeMonth(by: 1)
            } label: {
                Image(systemName: "chevron.right")
            }
            .accessibilityLabel("Next month")
        }
        .padding()
        .background(
            Color(uiColor: .secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 16)
        )
    }

    private var summaryCards: some View {
        HStack(spacing: 12) {
            summaryCard(
                title: "Income",
                amount: viewModel.income,
                color: BudgetTheme.income
            )

            summaryCard(
                title: "Expenses",
                amount: viewModel.expenses,
                color: BudgetTheme.expense
            )
        }
    }

    private func summaryCard(
        title: String,
        amount: Decimal,
        color: Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text(amount, format: .currency(code: "CAD"))
                .font(.title3.bold())
                .foregroundStyle(color)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            Color(uiColor: .secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 16)
        )
    }

    private var comparisonChart: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Income vs Expenses")
                .font(.headline)

            Chart {
                BarMark(
                    x: .value("Type", "Income"),
                    y: .value(
                        "Amount",
                        NSDecimalNumber(
                            decimal: viewModel.income
                        ).doubleValue
                    )
                )
                .foregroundStyle(BudgetTheme.income)
                .cornerRadius(8)

                BarMark(
                    x: .value("Type", "Expenses"),
                    y: .value(
                        "Amount",
                        NSDecimalNumber(
                            decimal: viewModel.expenses
                        ).doubleValue
                    )
                )
                .foregroundStyle(BudgetTheme.expense)
                .cornerRadius(8)
            }
            .frame(height: 200)
        }
        .padding()
        .background(
            Color(uiColor: .secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 20)
        )
    }

    private var categoryChart: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Expenses by category")
                .font(.headline)

            if categoryTotals.isEmpty {
                Text("No expenses for this month.")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding()
            } else {
                Chart {
                    ForEach(
                        Array(categoryTotals.enumerated()),
                        id: \.element.id
                    ) { index, item in
                        SectorMark(
                            angle: .value(
                                "Amount",
                                item.chartValue
                            ),
                            innerRadius: .ratio(0.65),
                            angularInset: 2
                        )
                        .cornerRadius(5)
                        .foregroundStyle(
                            palette[index % palette.count]
                        )
                        .accessibilityLabel(item.category.title)
                        .accessibilityValue(
                            item.amount.formatted(
                                .currency(code: "CAD")
                            )
                        )
                    }
                }
                .frame(height: 220)

                ForEach(
                    Array(categoryTotals.enumerated()),
                    id: \.element.id
                ) { index, item in
                    HStack(spacing: 10) {
                        Circle()
                            .fill(
                                palette[index % palette.count]
                            )
                            .frame(width: 10, height: 10)

                        Text(item.category.title)
                            .font(.subheadline)

                        Spacer()

                        VStack(alignment: .trailing, spacing: 4) {
                            Text(
                                item.amount,
                                format: .currency(code: "CAD")
                            )
                            .font(.subheadline.bold())

                            Text(
                                percentage(for: item.amount),
                                format: .percent.precision(
                                    .fractionLength(0)
                                )
                            )
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .padding()
        .background(
            Color(uiColor: .secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 20)
        )
    }

    private func percentage(for amount: Decimal) -> Double {
        guard viewModel.expenses > 0 else { return 0 }

        return NSDecimalNumber(
            decimal: amount / viewModel.expenses
        ).doubleValue
    }

    private func changeMonth(by value: Int) {
        if let month = Calendar.current.date(
            byAdding: .month,
            value: value,
            to: viewModel.selectedMonth
        ) {
            viewModel.selectedMonth = month
        }
    }
}
