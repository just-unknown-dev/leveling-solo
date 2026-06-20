# Leveling Solo

Leveling Solo is a Flutter life-management app with local-first data, XP-based progression, and optional Firebase cloud sync.

## Table of Contents

- [Quick Start](#quick-start)
- [Project Structure](#project-structure)
- [Environment Profiles](#environment-profiles)
- [Windows PowerShell Script](#windows-powershell-script)
- [Flutter And Dart Commands](#flutter-and-dart-commands)

## Quick Start

1. Install dependencies:
   - `flutter pub get`
2. Run in DEV profile:
   - `flutter run --dart-define=APP_ENV=DEV`

## Project Structure

```text
leveling_solo/
|- lib/
|  |- app/                 # App bootstrap, DI, routing, theming
|  |- core/                # Shared core services (env, firebase, data, leveling)
|  |- features/            # Feature modules (auth, habits, health, finances, profile, etc.)
|  |- shared/              # Reusable widgets and UI helpers
|  '- main.dart            # Entry point
|- assets/
|  '- data/                # Seed/config JSON grouped by domain
|- test/                   # Unit and logic tests
|- packages/
|  '- just_database/       # Local package override used by this app
|- scripts/
|  '- flutter_env.ps1      # Profile-aware run/build helper script
|- android/                # Android host project
|- ios/                    # iOS host project
|- windows/                # Windows host project
|- macos/                  # macOS host project
|- linux/                  # Linux host project
|- web/                    # Web host project assets
|- pubspec.yaml            # Dependencies and Flutter assets
'- README.md               # Project documentation
```

## Environment Profiles

Supported `APP_ENV` profiles:
- `DEV`
- `UAT`
- `PROD`

Profile files:
- `.env.dev`
- `.env.uat`
- `.env.prod`

Variables:
- `APP_ENV`: profile label (`DEV`, `UAT`, `PROD`).
- `FIREBASE_ENABLED`: `true` to initialize Firebase, `false` for local-only mode.

Notes:
- Loader uses `.env.dev` / `.env.uat` / `.env.prod` from `APP_ENV`.
- `.env` remains a fallback if profile files are missing.
- `APP_ENV` defaults to `DEV` when not provided.
- `.env` is gitignored for local overrides.
- `.env.example` is committed as a template.

## Windows PowerShell Script

Use `scripts/flutter_env.ps1` to run the app or build APKs with profile-aware `APP_ENV`.

Run examples:
- `powershell -ExecutionPolicy Bypass -File scripts/flutter_env.ps1 -Action run -AppEnv DEV -Mode debug`
- `powershell -ExecutionPolicy Bypass -File scripts/flutter_env.ps1 -Action run -AppEnv UAT -Mode profile`
- `powershell -ExecutionPolicy Bypass -File scripts/flutter_env.ps1 -Action run -AppEnv PROD -Mode release`

Build APK examples:
- `powershell -ExecutionPolicy Bypass -File scripts/flutter_env.ps1 -Action apk -AppEnv DEV -Mode debug`
- `powershell -ExecutionPolicy Bypass -File scripts/flutter_env.ps1 -Action apk -AppEnv UAT -Mode profile`
- `powershell -ExecutionPolicy Bypass -File scripts/flutter_env.ps1 -Action apk -AppEnv PROD -Mode release`

Interactive env prompt examples:
- `powershell -ExecutionPolicy Bypass -File scripts/flutter_env.ps1 -Action run -Mode debug`
- `powershell -ExecutionPolicy Bypass -File scripts/flutter_env.ps1 -Action apk -Mode release`

From an existing PowerShell session:
- `.\scripts\flutter_env.ps1 -Action run -AppEnv DEV -Mode debug`
- `.\scripts\flutter_env.ps1 -Action apk -AppEnv PROD -Mode release`

Optional flags:
- `-PubGet` to run `flutter pub get` first.
- `-PrintOnly` to preview commands without executing.

Important:
- Run the script from PowerShell, not from a Dart command context.

## Flutter And Dart Commands

Project setup:
- `flutter pub get`
- `flutter pub upgrade`
- `dart pub outdated`

Run app (direct Flutter):
- `flutter run --dart-define=APP_ENV=DEV`
- `flutter run --dart-define=APP_ENV=UAT`
- `flutter run --dart-define=APP_ENV=PROD`
- `flutter run --profile --dart-define=APP_ENV=UAT`
- `flutter run --release --dart-define=APP_ENV=PROD`

Build Android artifacts:
- `flutter build apk --debug --dart-define=APP_ENV=DEV`
- `flutter build apk --profile --dart-define=APP_ENV=UAT`
- `flutter build apk --release --dart-define=APP_ENV=PROD`
- `flutter build appbundle --release --dart-define=APP_ENV=PROD`

Quality and testing:
- `dart analyze`
- `flutter test`
- `flutter test test/finance_logic_test.dart`
- `flutter test --coverage`

Formatting and fixes:
- `dart format .`
- `dart fix --dry-run`
- `dart fix --apply`

Build runner:
- `dart run build_runner build`
- `dart run build_runner build --delete-conflicting-outputs`
- `dart run build_runner watch --delete-conflicting-outputs`
- `dart run build_runner clean`

Tooling and troubleshooting:
- `flutter doctor -v`
- `flutter clean`
- `flutter pub get`
- `flutter devices`

Optional release build numbers:
- `flutter build apk --release --dart-define=APP_ENV=PROD --build-name=1.0.0 --build-number=2`