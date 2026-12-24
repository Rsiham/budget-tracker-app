import SwiftUI

struct DashboardView: View {
    @ObservedObject var viewModel: BudgetViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                Text(viewModel.selectedMonth.formatted(
                    .dateTime.month(.wide).year()
                ))
                .foregroundStyle(.secondary)

                balanceCard

                Text("Recent transactions")
                    .font(.title2.bold())

                if viewModel.monthlyTransactions.isEmpty {
                    ContentUnavailableView(
                        "No transactions",
                        systemImage: "wallet.bifold",
                        description: Text(
                            "Your transactions will appear here."
                        )
                    )
                } else {
                    ForEach(
                        Array(viewModel.monthlyTransactions.prefix(5)),
                        id: \.objectID
                    ) { transaction in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(transaction.title ?? "")
                                .font(.headline)

                            Text(
                                (transaction.amount?.decimalValue ?? .zero)
                                    .formatted(.currency(code: "CAD"))
                            )
                            .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        Divider()
                    }
                }
            }
            .padding()
        }
        .navigationTitle("My Budget")
    }

    private var balanceCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Monthly balance")
                .font(.subheadline)

            Text(viewModel.balance.formatted(.currency(code: "CAD")))
                .font(.system(size: 36, weight: .bold))
                .minimumScaleFactor(0.5)

            Divider()
                .overlay(Color.white.opacity(0.3))

            HStack {
                summary(
                    title: "Income",
                    amount: viewModel.income,
                    icon: "arrow.down.left"
                )

                Spacer()

                summary(
                    title: "Expenses",
                    amount: viewModel.expenses,
                    icon: "arrow.up.right"
                )
            }
        }
        .foregroundStyle(.white)
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [
                    BudgetTheme.primary,
                    BudgetTheme.primary.opacity(0.8)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    private func summary(
        title: String,
        amount: Decimal,
        icon: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.subheadline)

            Text(amount.formatted(.currency(code: "CAD")))
                .font(.headline)
                .minimumScaleFactor(0.5)
        }
    }
}
