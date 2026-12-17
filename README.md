<p align="center">
  <img src="assets/logo-full.png" width="280" alt="GFSA logo" />
</p>

<h1 align="center">GFSA ERP Mobile App</h1>

<p align="center">
  The official Flutter mobile companion for the General Food Security Authority (GFSA) ERP platform.<br/>
  Employee self-service, HR transactions, attendance and payroll – in Arabic and English.
</p>

---

## Overview

**GFSA ERP** is a cross-platform Flutter application that gives GFSA employees secure, on-the-go access to the Authority's ERP services. It targets Android and iOS, with web and desktop scaffolding included in the repository.

| | |
|---|---|
| **Application ID** | `sa.gov.gfsa.gfsaApp` |
| **Version** | `2.0.8+108` (managed in `pubspec.yaml`) |
| **Min SDK / Target SDK** | Android 24 / 35 |
| **Languages** | Arabic (default, RTL) and English |
| **Flavors** | `debugApp` (`.alpha` suffix) · `releaseApp` |

## Key Features

- **Authentication** – username/password sign-in against the GFSA ERP backend, SMS/OTP two-factor verification, password reset, and biometric (fingerprint) login backed by a stored sign-in token.
- **Attendance** – daily and monthly attendance records, check-in/check-out with location awareness, attendance confirmation and shift scheduling.
- **Payroll & finance** – payslips, current and defined salary, dues, loans and vacation balance.
- **Requests & workflow** – new requests, request tracking, approvals, inbox/outbox, tasks and team views.
- **Employee services** – employee card, profile, training, job offers, insurance beneficiaries, travel lines and HR information.
- **Notifications** – Firebase Cloud Messaging with local notifications, in-app notification center, unread badges and per-user notification settings.
- **Content & extras** – dashboard, advertisements, policies, knowledge base, contact us, QR scanning and PDF generation/printing.

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter / Dart (SDK `>=3.4.1 <4.0.0`) |
| State management & routing | [GetX](https://pub.dev/packages/get) |
| Networking | Dio, `http`, [SignalR](https://pub.dev/packages/signalr_netcore) for real-time updates |
| Local storage | GetStorage, SQLite (`sqflite`) |
| Backend | GFSA ERP REST API (ASP.NET Zero-style `/api` endpoints) |
| Push & local notifications | `firebase_messaging`, `flutter_local_notifications` |
| Authentication | `local_auth` (biometrics), OTP flow |
| UI | Material Design, `flutter_screenutil` responsive sizing, `Tajawal` and `Cairo` fonts |
| Documents | `pdf`, `printing`, `file_picker`, `image_picker` |
| Device services | `geolocator`, `mobile_scanner`, `connectivity_plus`, `device_info_plus`, `flutter_background_service` |

## Architecture

The app follows a layered structure built around **GetX** (state, dependency injection and navigation):

```
lib/
├── controller/     # Business logic, state (GetxController), API clients, session handling
│   ├── apiservice/ # Typed API services
│   └── network/    # Dio setup, interceptors, bindings
├── model/          # Plain data models
├── repository/     # Data repositories
├── router/         # Route constants, pages and custom router
├── screen/         # Feature screens grouped by domain (attendance, payslip, requests, ...)
├── widget/         # Shared reusable widgets
├── language/       # Localization controllers and translation dictionaries
├── map/            # Map-related helpers
└── generated/      # Generated sources
```

- Screens are grouped by business domain under `lib/screen/`.
- Controllers are registered through GetX bindings (see `lib/controller/network/bindings.dart`).
- Responsive layout uses `flutter_screenutil` with a `600 × 1000` design size.
- Authentication tokens are persisted with GetStorage and guarded by session-timeout logic (`gfsa_session_guard.dart`).

## Getting Started

### Prerequisites

- Flutter SDK 3.24+ (Dart `>=3.4.1 <4.0.0`)
- Android Studio (Android SDK 35) or Xcode for iOS
- A configured Firebase project (`google-services.json` / `GoogleService-Info.plist`) for push notifications

### Installation

```bash
flutter pub get
```

> On Windows, `pub get.sh` is available as a convenience wrapper.

### Run

```bash
# Debug build (debugApp flavor, applicationId suffix ".alpha")
flutter run --flavor debugApp -t lib/main.dart

# Release build
flutter run --release --flavor releaseApp -t lib/main.dart
```

### Build

```bash
# Android APK
flutter build apk --release --flavor releaseApp

# Android App Bundle for Play Store
flutter build appbundle --release --flavor releaseApp

# iOS
flutter build ios --release
```

Release signing expects a `key.properties` file and keystore in `android/`; without it, the release build falls back to debug signing (see `android/app/build.gradle`).

### Tests

```bash
flutter test
```

## Localization & Theming

- Supported locales: `ar` (default) and `en`, with automatic RTL/LTR directionality.
- Translations are managed in `lib/language/translations.dart`; call `.tr` / `.trParams()` on user-facing strings.
- Light and dark themes are generated in `lib/screen/text_theme.dart` and controlled by `AppThemeController`.
- Custom fonts: **Tajawal** (regular) and **Cairo** (semi-bold), declared in `pubspec.yaml`.

## Versioning

The app version lives in `pubspec.yaml` (`version: 2.0.8+108`) and is propagated to Android/iOS by the Flutter tooling. In-app update prompting is handled by the `upgrader` package.

## Contributing

1. Create a feature branch from the main branch.
2. Follow the existing GetX layering: add screens under `lib/screen/<domain>/`, controllers under `lib/controller/`, and register routes in `lib/router/`.
3. Keep user-facing strings localized (Arabic + English).
4. Run `flutter analyze` and `flutter test` before opening a pull request.

## License

Proprietary software of the General Food Security Authority (GFSA). All rights reserved.
