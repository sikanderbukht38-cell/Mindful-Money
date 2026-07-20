# MindfulMoney — Flutter Version

Smart Personal Finance & Subscription Awareness App

## Setup Instructions

### 1. Install Flutter
Download Flutter SDK from https://flutter.dev/docs/get-started/install

### 2. Install Dependencies
```bash
cd mindfulmoney_flutter
flutter pub get
```

### 3. Run the App
```bash
flutter run
```

### 4. Build APK
```bash
flutter build apk --release
```
APK will be at: `build/outputs/flutter-apk/app-release.apk`

---

## Login Credentials
- **Email:** admin@gmail.com
- **Password:** admin

---

## Features
- ✅ Login / Signup / Logout
- ✅ Add & View Expenses with categories
- ✅ Add & View Subscriptions with emoji icons
- ✅ Digital Clutter Score
- ✅ Cost Per Use tracker
- ✅ Cancel Suggestions
- ✅ Monthly Budget tracker
- ✅ Data saved with SharedPreferences
- ✅ Dark red professional theme

---

## Tech Stack
| Item | Technology |
|------|-----------|
| Language | Dart |
| Framework | Flutter |
| State Management | Provider |
| Storage | SharedPreferences |
| Architecture | MVVM-like (Provider pattern) |

---

## Project Structure
```
lib/
├── main.dart
├── theme.dart
├── models/
│   ├── expense.dart
│   ├── subscription.dart
│   └── user.dart
├── providers/
│   └── finance_provider.dart
└── screens/
    ├── login_screen.dart
    ├── signup_screen.dart
    ├── dashboard_screen.dart
    ├── add_expense_screen.dart
    ├── expense_list_screen.dart
    ├── add_subscription_screen.dart
    └── subscription_list_screen.dart
```
