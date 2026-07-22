# Expense Tracker

A cross-platform expense tracking app built with Flutter. Add income and
expense transactions, browse them grouped by day, search and filter, and
visualize spending with charts — all backed by a local SQLite database.

## Features

- **Transactions** — add, edit, and delete income/expense entries with
  category, date, and optional notes; swipe-to-delete with undo
- **Search & filters** — full-text search plus filters by category and date
  range (this week / this month / this year)
- **Insights** — pie chart of spending by category and a 6-month bar chart
  of net income vs. expense, built with `fl_chart`
- **Persistence** — transactions are stored locally in SQLite (`sqflite`,
  with `sqflite_common_ffi` for desktop/test targets)
- **Dark mode** — theme preference persisted with `shared_preferences`
- **Tested** — unit tests cover totals, search filtering, and deletion via
  an in-memory database

## Architecture

```
lib/
  models/       Transaction and category data models
  services/     SQLite database access, settings persistence
  providers/    App state (Provider / ChangeNotifier)
  screens/      Top-level pages (transactions, insights, settings, add/edit)
  widgets/      Reusable UI components
  utils/        Theming and formatting helpers
```

State management uses the `provider` package. `TransactionProvider` owns
the transaction list, derived totals, and filtering; `ThemeProvider` owns
the light/dark preference. The database layer is injected into
`TransactionProvider`, which makes it straightforward to swap in an
in-memory database for tests.

## Getting Started

```bash
flutter pub get
flutter run
```

Run the test suite:

```bash
flutter test
```

Build a release APK:

```bash
flutter build apk --release --split-per-abi
```

## Tech Stack

Flutter · Dart · Provider · SQLite (sqflite) · fl_chart · shared_preferences
