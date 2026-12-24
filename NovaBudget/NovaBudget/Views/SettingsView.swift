import SwiftUI

enum AppAppearance: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        rawValue.capitalized
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

struct SettingsView: View {
    @AppStorage("appAppearance")
    private var appearance: AppAppearance = .system

    var body: some View {
        Form {
            Section("Preferences") {
                Picker(selection: $appearance) {
                    ForEach(AppAppearance.allCases) { item in
                        Text(item.title).tag(item)
                    }
                } label: {
                    Label(
                        "Appearance",
                        systemImage: "circle.lefthalf.filled"
                    )
                }

                LabeledContent {
                    Text("CAD")
                } label: {
                    Label(
                        "Currency",
                        systemImage: "dollarsign.circle"
                    )
                }
            }

            Section("Privacy") {
                Label(
                    "Local data storage",
                    systemImage: "lock.shield"
                )

                Text(
                    "NovaBudget stores your financial data locally. No account is required and transactions are not sent to a server."
                )
                .font(.footnote)
                .foregroundStyle(.secondary)
            }

            Section("About") {
                LabeledContent(
                    "Application",
                    value: "NovaBudget"
                )

                LabeledContent(
                    "Version",
                    value: Bundle.main.infoDictionary?[
                        "CFBundleShortVersionString"
                    ] as? String ?? "1.0"
                )

                LabeledContent(
                    "Developer",
                    value: "Siham Rafai"
                )

                if let url = URL(
                    string: "https://github.com/Rsiham/budget-tracker-app"
                ) {
                    Link(destination: url) {
                        Label(
                            "GitHub repository",
                            systemImage: "chevron.left.forwardslash.chevron.right"
                        )
                    }
                }
            }

            Section {
                VStack(spacing: 10) {
                    Image(systemName: "wallet.bifold.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(BudgetTheme.primary)

                    Text("NovaBudget")
                        .font(.headline)

                    Text("Make every dollar count.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            }
            .listRowBackground(Color.clear)
        }
        .navigationTitle("Settings")
    }
}
