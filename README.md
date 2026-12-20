<img src="docs/icon.png" width="96" alt="App icon">

# محفظتي (My Wallet)

[العربية](README.ar.md)

An Arabic, right-to-left Flutter app for tracking monthly income, expenses and
savings. Everything is stored on the phone: no account, no server.

<p>
  <img src="docs/home.png" width="200" alt="Home screen with the monthly balance">
  <img src="docs/entries.png" width="200" alt="List of this month's entries">
  <img src="docs/analysis.png" width="200" alt="Spending by category">
  <img src="docs/goals.png" width="200" alt="Savings goals">
</p>

## Features

- Monthly balance, savings rate and progress towards a savings target.
- Income and expense entries with a description, category and date.
- Spending breakdown by category, with a tip about the largest one.
- Separate savings goals that can be funded over time.
- Accepts Arabic (٠-٩), Persian (۰-۹) and Western digits.
- Adapts to large system text and very large amounts.

## Run it

Requires Flutter 3.38 or later.

```bash
flutter pub get
flutter run
```

Storage is implemented for Android and iOS. The app has been tested on Android;
the iOS version has not been built yet.

## Tests

```bash
flutter analyze
flutter test
```

The tests cover the calculations, saving and loading, input parsing, and the
main flow of each screen.

## How it's built

| Folder | Contents |
|---|---|
| `lib/models` | Entries and goals, with JSON conversion |
| `lib/state` | `Wallet`, a `ChangeNotifier` with all calculations, shared through an `InheritedNotifier` |
| `lib/data` | Key-value storage over a platform channel |
| `lib/core` | Theme, number formatting and parsing, categories |
| `lib/screens` | One file per screen |
| `lib/widgets` | Shared widgets, forms and dialogs |

The app uses no third-party packages at runtime. Storage goes through a small
platform channel to `SharedPreferences` on Android
([MainActivity.kt](android/app/src/main/kotlin/com/zaid/wallet_app/MainActivity.kt))
and `UserDefaults` on iOS ([AppDelegate.swift](ios/Runner/AppDelegate.swift)).

## Planned

- Browse past months
- Edit entries and goals
- Separate categories for income
