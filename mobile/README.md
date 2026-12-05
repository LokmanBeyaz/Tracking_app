# Mobile Client — Price Tracker (Flutter)

Cross-platform Flutter mobile client built with **Riverpod**, **GoRouter**, **Dio**, **FL Chart**, and **Easy Localization**.

## Layer Overview

- `lib/core/`: Environment-configurable `ApiConstants` (`--dart-define=API_BASE_URL`), `AppRouter`, `AppTheme` (light/dark), `AppResponsive`, and `LocalizationConfig`.
- `lib/models/`: Immutable data models (`ProductModel`, `UserModel`) with image deduplication and marketplace extraction.
- `lib/providers/`: Riverpod controllers for auth, products, product details, analytics, and notifications.
- `lib/services/`: Dio HTTP services and notification integrations (FCM, local notifications, Workmanager).
- `lib/screens/` & `lib/widgets/`: Feature-grouped screens and reusable UI components.
- `lib/utils/`: Turkish/international price parsing & formatting (`PriceUtils`), relative dates, dialogs, toasts, and structured logger (`AppLogger`).

## Configuration & Run

1. Install packages:
   ```bash
   flutter pub get
   ```
2. *(Optional)* Configure Firebase for FCM push notifications:
   - Run `flutterfire configure` to populate `lib/firebase_options.dart` and platform config files, or copy `android/app/google-services.json.example` to `android/app/google-services.json`.
   - If left unconfigured, the app detects placeholder options and safely skips Firebase initialization.
3. Run the app against your backend API:
   ```bash
   flutter run --dart-define=API_BASE_URL=http://localhost:3000/api
   ```
4. Static analysis & unit tests:
   ```bash
   flutter analyze
   flutter test
   ```
