import SwiftUI

struct TransactionFormView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: BudgetViewModel

    private let transaction: BudgetTransaction?

    @State private var title = ""
    @State private var amount = ""
    @State private var type: TransactionType = .expense
    @State private var category: TransactionCategory = .groceries
    @State private var date = Date()
    @State private var note = ""
    @State private var formError: String?

    init(
        viewModel: BudgetViewModel,
        transaction: BudgetTransaction? = nil
    ) {
        self.viewModel = viewModel
        self.transaction = transaction

        if let transaction {
            let initialType = TransactionType(
                rawValue: transaction.type ?? ""
            ) ?? .expense

            let initialCategory = TransactionCategory(
                rawValue: transaction.category ?? ""
            )

            _title = State(initialValue: transaction.title ?? "")
            _amount = State(
                initialValue: transaction.amount?.stringValue ?? ""
            )
            _type = State(initialValue: initialType)
            _category = State(
                initialValue: initialCategory?.type == initialType
                    ? initialCategory!
                    : TransactionCategory.categories(for: initialType)[0]
            )
            _date = State(initialValue: transaction.date ?? Date())
            _note = State(initialValue: transaction.note ?? "")
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Transaction type") {
                    Picker("Type", selection: $type) {
                        ForEach(TransactionType.allCases) { item in
                            Text(item.title).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: type) { _, newType in
                        category = TransactionCategory
                            .categories(for: newType)[0]
                    }
                }

                Section("Details") {
                    TextField("Title", text: $title)

                    TextField("Amount (CAD)", text: $amount)
                        .keyboardType(.decimalPad)

                    Picker("Category", selection: $category) {
                        ForEach(
                            TransactionCategory.categories(for: type)
                        ) { item in
                            Label(item.title, systemImage: item.icon)
                                .tag(item)
                        }
                    }

                    DatePicker(
                        "Date",
                        selection: $date,
                        displayedComponents: .date
                    )
                }

                Section("Note") {
                    TextField("Optional note", text: $note, axis: .vertical)
                        .lineLimit(3...6)
                }

                if let formError {
                    Section {
                        Text(formError)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle(transaction == nil ? "New transaction" : "Edit transaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .fontWeight(.semibold)
                }
            }
        }
        .tint(BudgetTheme.primary)
    }

    private func save() {
        formError = nil

        let normalized = amount
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: ".")

        guard normalized.range(
            of: #"^[0-9]+(\.[0-9]{1,2})?$"#,
            options: .regularExpression
        ) != nil,
        let value = Decimal(
            string: normalized,
            locale: Locale(identifier: "en_US_POSIX")
        ), value > 0 else {
            formError = "Enter a valid positive amount with up to two decimal places."
            return
        }

        if viewModel.save(
            transaction: transaction,
            title: title,
            amount: value,
            type: type,
            category: category,
            date: date,
            note: note
        ) {
            dismiss()
        } else {
            formError = viewModel.errorMessage
        }
    }
}
