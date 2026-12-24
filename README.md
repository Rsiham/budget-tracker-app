# NovaBudget — Native iOS Budget Tracker

![iOS CI](https://github.com/Rsiham/budget-tracker-app/actions/workflows/ios-ci.yml/badge.svg)
![Swift](https://img.shields.io/badge/Swift-6-orange)
![Platform](https://img.shields.io/badge/iOS-18.2%2B-blue)
![Tests](https://img.shields.io/badge/Unit%20Tests-34%20passed-brightgreen)

NovaBudget is a native iOS personal finance application designed to help users track income, manage expenses and visualize their monthly budget.

## Features

- Monthly financial dashboard
- Create, edit and delete transactions
- Income and expense categories
- Monthly statistics and expense breakdown
- Interactive charts using Swift Charts
- Local persistence with Core Data
- System, Light and Dark appearance
- Persistent appearance preferences
- CAD currency support
- Isolated Debug demo mode

## Screenshots

| Dashboard | Transactions | Statistics |
|---|---|---|
| <img src="screenshots/01-dashboard.png" width="240"> | <img src="screenshots/02-transactions.png" width="240"> | <img src="screenshots/03-statistics.png" width="240"> |

| Settings | Dark Mode |
|---|---|
| <img src="screenshots/04-settings.png" width="240"> | <img src="screenshots/05-dark-mode.png" width="240"> |

All screenshots use fictional financial data.

## Technology Stack

| Technology | Purpose |
|---|---|
| Swift | Native iOS development |
| SwiftUI | Declarative user interface |
| Core Data | Local data persistence |
| Swift Charts | Financial data visualization |
| Combine | Reactive state management |
| AppStorage | User preferences |
| XCTest | Automated testing |
| GitHub Actions | Continuous integration |

## Architecture

The application follows the MVVM architecture with a repository layer.

    SwiftUI Views
          |
    BudgetViewModel
          |
    TransactionRepository
          |
       Core Data

Responsibilities are separated between presentation,
business logic and data persistence.

## Automated Testing

34 automated tests passed locally.

| Test suite | Tests |
|---|---:|
| TransactionRepositoryTests | 12 |
| BudgetViewModelTests | 9 |
| TransactionCategoryTests | 7 |
| AppAppearanceTests | 6 |
| Total | 34 |

Tests cover transaction operations, validation,
monthly calculations, category rules and appearance preferences.

GitHub Actions automatically builds and tests the application
on pushes and pull requests targeting main.

## Getting Started

Requirements:

- Xcode 16.2 or compatible newer version
- iOS 18.2 or later
- iPhone simulator

Clone the repository:

    git clone https://github.com/Rsiham/budget-tracker-app.git
    cd budget-tracker-app
    open NovaBudget/NovaBudget.xcodeproj

Select an iPhone simulator and run the application.

## Demo Mode

A Debug-only demo mode provides fictional transactions
using an isolated in-memory Core Data store.

After building and installing the Debug application
on a booted simulator, run:

    xcrun simctl terminate booted com.sihamrafai.NovaBudget
    xcrun simctl launch booted com.sihamrafai.NovaBudget --demo

Demo transactions do not modify the user's persistent database.

## Privacy

NovaBudget stores transactions locally using Core Data.
No account, backend server or analytics service is required.

## Current Scope

- Single currency: CAD
- Local storage
- No bank integration
- No cloud synchronization
- Portfolio demonstration, not an App Store release

## Author

**Siham Rafai**

Full-Stack and Mobile Developer — Montreal, Canada

[GitHub Profile](https://github.com/Rsiham)
