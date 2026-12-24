import Foundation

enum TransactionCategory: String, CaseIterable, Identifiable {
    case salary
    case freelance
    case otherIncome
    case groceries
    case housing
    case transport
    case shopping
    case health
    case education
    case entertainment
    case bills
    case otherExpense

    var id: String { rawValue }

    var type: TransactionType {
        switch self {
        case .salary, .freelance, .otherIncome:
            return .income
        default:
            return .expense
        }
    }

    var title: String {
        switch self {
        case .salary: return "Salary"
        case .freelance: return "Freelance"
        case .otherIncome: return "Other income"
        case .groceries: return "Groceries"
        case .housing: return "Housing"
        case .transport: return "Transport"
        case .shopping: return "Shopping"
        case .health: return "Health"
        case .education: return "Education"
        case .entertainment: return "Entertainment"
        case .bills: return "Bills"
        case .otherExpense: return "Other expense"
        }
    }

    var icon: String {
        switch self {
        case .salary: return "banknote"
        case .freelance: return "laptopcomputer"
        case .otherIncome: return "plus.circle"
        case .groceries: return "cart"
        case .housing: return "house"
        case .transport: return "car"
        case .shopping: return "bag"
        case .health: return "heart"
        case .education: return "book"
        case .entertainment: return "film"
        case .bills: return "doc.text"
        case .otherExpense: return "ellipsis.circle"
        }
    }

    static func categories(for type: TransactionType) -> [Self] {
        allCases.filter { $0.type == type }
    }
}
