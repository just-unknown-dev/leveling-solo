# Leveling Solo

A new Flutter project.

## Environment Setup

This project supports APP_ENV profiles: DEV, UAT, PROD.

1. Edit profile files as needed:
	- `.env.dev`
	- `.env.uat`
	- `.env.prod`
2. Run with the target profile:
	- `flutter run --dart-define=APP_ENV=DEV`
	- `flutter run --dart-define=APP_ENV=UAT`
	- `flutter run --dart-define=APP_ENV=PROD`

Variables:
- `APP_ENV`: profile label (`DEV`, `UAT`, `PROD`).
- `FIREBASE_ENABLED`: `true` to initialize Firebase, `false` for local-only mode.

Notes:
- Loader uses `.env.dev` / `.env.uat` / `.env.prod` from `APP_ENV`.
- `.env` remains a fallback if profile files are missing.
- `APP_ENV` defaults to `DEV` when not provided.
- `.env` is gitignored for local overrides.
- `.env.example` is committed as the template.

## Run/Build Script (Windows PowerShell)

Use `scripts/flutter_env.ps1` to run the app or build APKs with a profile.

Examples:
- `powershell -ExecutionPolicy Bypass -File scripts/flutter_env.ps1 -Action run -AppEnv DEV -Mode debug`
- `powershell -ExecutionPolicy Bypass -File scripts/flutter_env.ps1 -Action run -AppEnv UAT -Mode profile`
- `powershell -ExecutionPolicy Bypass -File scripts/flutter_env.ps1 -Action apk -AppEnv PROD -Mode release`

Optional flags:
- `-PubGet` to run `flutter pub get` first.
- `-PrintOnly` to preview the command without executing.