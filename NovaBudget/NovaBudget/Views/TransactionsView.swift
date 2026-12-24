import SwiftUI

struct TransactionsView: View {
    @ObservedObject var viewModel: BudgetViewModel
    @State private var showForm = false
    @State private var editingTransaction: BudgetTransaction?
    @State private var pendingDeletion: [BudgetTransaction] = []
    @State private var showDeleteConfirmation = false

    var body: some View {
        Group {
            if viewModel.transactions.isEmpty {
                ContentUnavailableView(
                    "No transactions",
                    systemImage: "list.bullet.rectangle",
                    description: Text("Add your first transaction.")
                )
            } else {
                List {
                    ForEach(
                        viewModel.transactions,
                        id: \.objectID
                    ) { transaction in
                        Button {
                            editingTransaction = transaction
                        } label: {
                            transactionRow(transaction)
                        }
                        .buttonStyle(.plain)
                    }
                    .onDelete { offsets in
                        let items = offsets.map {
                            viewModel.transactions[$0]
                        }

                        pendingDeletion = items
                        showDeleteConfirmation = true
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle("Transactions")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showForm = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                }
                .accessibilityLabel("Add transaction")
            }
        }
        .sheet(isPresented: $showForm) {
            TransactionFormView(viewModel: viewModel)
        }
        .sheet(item: $editingTransaction) { transaction in
            TransactionFormView(
                viewModel: viewModel,
                transaction: transaction
            )
        }
        .confirmationDialog(
            "Delete transaction?",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                for item in pendingDeletion {
                    viewModel.delete(item)
                }
                pendingDeletion = []
            }

            Button("Cancel", role: .cancel) {
                pendingDeletion = []
            }
        } message: {
            Text("This action cannot be undone.")
        }
        .alert(
            "Error",
            isPresented: Binding(
                get: {
                    viewModel.errorMessage != nil
                        && !showForm
                        && editingTransaction == nil
                },
                set: { visible in
                    if !visible {
                        viewModel.errorMessage = nil
                    }
                }
            )
        ) {
            Button("OK") {
                viewModel.errorMessage = nil
            }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    private func transactionRow(
        _ transaction: BudgetTransaction
    ) -> some View {
        let isIncome = transaction.type == "income"

        let category = TransactionCategory(
            rawValue: transaction.category ?? ""
        )

        return HStack(spacing: 12) {
            Image(systemName: category?.icon ?? "wallet.bifold")
                .font(.title3)
                .foregroundStyle(BudgetTheme.primary)
                .frame(width: 44, height: 44)
                .background(BudgetTheme.primary.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.title ?? "")
                    .font(.headline)

                Text(category?.title ?? "Other")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if let date = transaction.date {
                    Text(date.formatted(date: .abbreviated, time: .omitted))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Text(
                (isIncome ? "+" : "-") +
                (transaction.amount?.decimalValue ?? .zero)
                    .formatted(.currency(code: "CAD"))
            )
            .font(.subheadline.bold())
            .foregroundStyle(
                isIncome ? BudgetTheme.income : BudgetTheme.expense
            )
        }
        .padding(.vertical, 4)
    }
}
