# Leveling Solo

Leveling Solo is a Flutter life-management app with local-first data, XP-based progression, and optional Firebase cloud sync.

## Table of Contents

- [Quick Start](#quick-start)
- [Project Structure](#project-structure)
- [Environment Profiles](#environment-profiles)
- [Windows PowerShell Script](#windows-powershell-script)
- [Translations](#translations)
- [Firebase](#firebase)
- [Releasing](#releasing)
- [Flutter And Dart Commands](#flutter-and-dart-commands)

## Quick Start

1. Clone with submodules (the `just_database` engine lives in `packages/`):
   - `git clone --recurse-submodules <repo>` or, in an existing clone, `git submodule update --init`
2. Install dependencies:
   - `flutter pub get`
3. Run in DEV profile:
   - `flutter run --dart-define-from-file=env/dev.json`

## Project Structure

```text
leveling_solo/
|- lib/
|  |- app/                 # App bootstrap, DI, routing, theming
|  |- core/                # Shared core services (env, firebase, data, leveling)
|  |- features/            # Feature modules (auth, habits, health, finances, profile, etc.)
|  |- shared/              # Reusable widgets and UI helpers
|  |- l10n/                # ARB translations (app_<lang>.arb) + generated code
|  '- main.dart            # Entry point
|- assets/
|  |- data/                # Config JSON grouped by domain (finance copy has
|  |                       #   translations under data/finances/l10n/<lang>/)
|  |- fonts/               # Bundled DM Sans + Newsreader (OFL)
|  '- legal/               # Privacy policy (in-app and web/privacy.html)
|- test/                   # Unit and logic tests
|- packages/
|  |- leveling_core/       # Pure-Dart game rules (workspace package): dates, ids,
|  |                       #   habit/quest/health/finance progression, XP ledger
|  '- just_database/       # just_database engine (git submodule)
|- docs/                   # ADRs, release checklist, Play Store forms
|- firestore.rules         # Security rules (tests in firestore-tests/)
|- env/                    # Compile-time profiles: dev.json, uat.json, prod.json
|- scripts/
|  '- flutter_env.ps1      # Profile-aware run/build helper script
|- tool/                   # Generators (privacy page)
|- android/                # Android host project (primary target)
|- ios/                    # iOS host project (not maintained)
|- web/                    # Web host project assets
|- pubspec.yaml            # Dependencies and Flutter assets
'- README.md               # Project documentation
```

## Environment Profiles

Supported `APP_ENV` profiles:
- `DEV`
- `UAT`
- `PROD`

Profile files (committed, no secrets):
- `env/dev.json`
- `env/uat.json`
- `env/prod.json`

Variables:
- `APP_ENV`: profile label (`DEV`, `UAT`, `PROD`).
- `FIREBASE_ENABLED`: `true` to initialize Firebase, `false` for local-only mode.
- `GOOGLE_SERVER_CLIENT_ID`: Firebase Auth's Google **web** client id, needed for Google Sign-In on Android.
- `RECAPTCHA_SITE_KEY`: reCAPTCHA Enterprise site key for App Check on the web (web App Check is off while empty).

Notes:
- Profiles are compile-time values passed with `--dart-define-from-file=env/<profile>.json`; nothing is bundled as an asset.
- Without a profile, release builds resolve to `PROD` and debug/profile builds to `DEV`.
- Never put secrets in these files: they are compiled into the app.

## Windows PowerShell Script

Use `scripts/flutter_env.ps1` to run the app or build APKs with profile-aware `APP_ENV`.

Run examples:
- `powershell -ExecutionPolicy Bypass -File scripts/flutter_env.ps1 -Action run -AppEnv DEV -Mode debug`
- `powershell -ExecutionPolicy Bypass -File scripts/flutter_env.ps1 -Action run -AppEnv UAT -Mode profile`
- `powershell -ExecutionPolicy Bypass -File scripts/flutter_env.ps1 -Action run -AppEnv PROD -Mode release`

Build examples (`-Action apk`, `appbundle` or `web`; release Android builds are obfuscated, with symbols in `build/symbols/<env>`):
- `powershell -ExecutionPolicy Bypass -File scripts/flutter_env.ps1 -Action appbundle -AppEnv PROD -Mode release`
- `powershell -ExecutionPolicy Bypass -File scripts/flutter_env.ps1 -Action web -AppEnv PROD -Mode release`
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

## Translations

UI strings live in `lib/l10n/app_<lang>.arb`; English (`app_en.arb`) is the template. Launch languages: English, Hindi, Simplified Chinese, Korean, Japanese, German, Brazilian Portuguese, Swedish and French.

- Widgets read strings with `context.l10n.someKey`; code without a `BuildContext` (enum labels, notification text) uses `L10n.current.someKey`.
- After editing an ARB file run `flutter gen-l10n` (`flutter run`/`build` also regenerate). Untranslated keys are listed in `build/l10n_untranslated.json`.
- Check a translation with `python tool/l10n_check.py <lang>`: missing keys, changed placeholders, broken plural branches and the finance JSON structure.
- In plural messages write the singular as `=1{{count} day}`, not `=1{1 day}`: gen-l10n maps `=1` to the CLDR `one` case, which also covers 0 in French, Portuguese and Hindi.
- The finance level copy, subcategories and tags are JSON data: English in `assets/data/finances/`, translations with the same file names in `assets/data/finances/l10n/<lang>/`. Missing translated files fall back to English.
- Numbers and dates follow the device region when it matches the app language (for example `en_IN` keeps lakh/crore grouping).

## Firebase

One Firebase project (`leveling-solo-2685a`) serves every profile; each synced document carries an `env` field.

- Data: `users/{uid}/{collection}/{id}` plus `users/{uid}/profile/main` for synced settings. Rules: `firestore.rules`.
- Rules tests run in the emulator (Java 21 and Node 22): `firebase emulators:exec --only firestore --project demo-leveling "npm --prefix firestore-tests test"` after `npm install --prefix firestore-tests`.
- Deploy rules and indexes: `firebase deploy --only firestore`. Web hosting: `firebase deploy --only hosting` after a web build.
- The XP ledger is written by the client in this build; see `docs/adr/0001-xp-authority-and-social.md` for the switch to server-side XP.

## Releasing

Follow `docs/release-checklist.md` (signing, Google Sign-In fingerprints, App Check, Crashlytics symbols, Play Console forms). Data Safety answers are in `docs/play-store/data-safety.md`. The privacy policy source is `assets/legal/privacy_policy.md`; regenerate the static page with `dart run tool/generate_privacy_html.dart`.

## Flutter And Dart Commands

Project setup:
- `flutter pub get`
- `flutter pub upgrade`
- `dart pub outdated`

Run app (direct Flutter):
- `flutter run --dart-define-from-file=env/dev.json`
- `flutter run --dart-define-from-file=env/uat.json`
- `flutter run --dart-define-from-file=env/prod.json`
- `flutter run --profile --dart-define-from-file=env/uat.json`
- `flutter run --release --dart-define-from-file=env/prod.json`
- `flutter run -d chrome --dart-define-from-file=env/dev.json`

Build artifacts:
- `flutter build apk --debug --dart-define-from-file=env/dev.json`
- `flutter build apk --profile --dart-define-from-file=env/uat.json`
- `flutter build apk --release --dart-define-from-file=env/prod.json`
- `flutter build appbundle --release --dart-define-from-file=env/prod.json`
- `flutter build web --release --dart-define-from-file=env/prod.json`

Quality and testing:
- `flutter gen-l10n`
- `flutter analyze`
- `flutter test` (app: data layer, XP engine, controllers)
- `cd packages/leveling_core && dart test` (game rules + golden XP ledger)
- `cd packages/leveling_core && dart test -p chrome` (same rules on the web)
- `flutter test --coverage`

Regenerating data:
- `cd packages/leveling_core && dart run tool/generate_ppp_table.dart` (World Bank PPP table)
- `cd packages/leveling_core && UPDATE_GOLDENS=true dart test test/ledger_test.dart` (only when `XpPolicy` changes on purpose)

Formatting and fixes:
- `dart format .`
- `dart fix --dry-run`
- `dart fix --apply`

Tooling and troubleshooting:
- `flutter doctor -v`
- `flutter clean`
- `flutter pub get`
- `flutter devices`

Optional release build numbers:
- `flutter build apk --release --dart-define-from-file=env/prod.json --build-name=1.0.0 --build-number=2`