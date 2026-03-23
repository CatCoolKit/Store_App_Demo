# Store App Demo

Mobile store demo built with **Flutter**.

## Prerequisites

- Flutter SDK installed
- An Android device (for APK install) + USB debugging enabled
- `adb` available in your PATH (usually comes with Android Platform Tools)

## Setup

1. Open the project folder.
2. Install dependencies:
   ```bash
   flutter pub get
   ```

## Run (for development)

```bash
flutter run
```

## Build APK

### Debug APK (recommended for testing on your phone)

```bash
flutter build apk --debug
```

APK output:
- `build/app/outputs/flutter-apk/app-debug.apk`

### Release APK (for distribution)

```bash
flutter build apk --release
```

Output:
- `build/app/outputs/flutter-apk/app-release.apk`

> Note: Release builds normally require signing configuration.

## Install APK on a real Android device

1. Connect your phone via USB
2. Enable **Developer options** → **USB debugging**
3. Verify device:
   ```bash
   adb devices
   ```
4. Install (debug):
   ```bash
   adb install -r "build/app/outputs/flutter-apk/app-debug.apk"
   ```

## Login & Onboarding

On app start, the app shows **Onboarding** first, then navigates to **Login** via the button.

## Demo Login Account

Use the following credentials to log in:

- Phone: `0900000000`
- Password: `123456`

## Cursor files

The repository ignores Cursor workspace files under `.cursor/` via `.gitignore` to avoid committing them.

# store_app_demo

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
