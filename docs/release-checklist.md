# Release checklist (Android, then web)

Steps to take a build from this repo to the Play Store and Firebase Hosting. Items marked **once** only need doing for the first release.

Firebase project: `leveling-solo-2685a` (one project for DEV, UAT and PROD; every synced document carries an `env` field).

## 1. Repository (once)

- [ ] Register just_database as a submodule pinned to the durability branch:
      `git submodule add -b feat/durable-persistence https://github.com/just-unknown-dev/just-database.git packages/just_database`
      (the folder already exists with that branch checked out; move it aside first, then add the submodule and check the same commit out).
- [ ] Remove the desktop runners: `git rm -r windows linux macos`.
- [ ] Remove the `.env*` and empty `assets/data/{health,habits,custom}/` entries from the `flutter: assets:` list in `pubspec.yaml`. Configuration now comes from `env/*.json` via `--dart-define-from-file`.
- [ ] Commit the Firebase client config so clean clones and CI build: remove `firebase_options.dart`, `google-services.json` and `firebase.json` from `.gitignore`. These are identifiers, not secrets; access is protected by the security rules and App Check.
- [ ] Commit `pubspec.lock`.

## 2. Firebase console (once)

- [ ] Authentication, sign-in providers: enable **Anonymous**, **Email/Password** and **Google**.
- [ ] Authentication, settings: add the Hosting domains (`leveling-solo-2685a.web.app`, any custom domain) to **Authorized domains**.
- [ ] Google Sign-In on Android: add the SHA-1 and SHA-256 fingerprints of the **debug key**, the **upload key** and the **Play app signing key** (Play Console, Test and release, App integrity) to the Android app in Project settings. Download the new `google-services.json`.
- [ ] Copy the **Web client ID** (Authentication, Google provider, Web SDK configuration) into `GOOGLE_SERVER_CLIENT_ID` in `env/*.json`.
- [ ] App Check:
  - Android: register the app with **Play Integrity** (link the Play Console app to the Firebase/Cloud project).
  - Web: create a **reCAPTCHA Enterprise** key and put the site key in `RECAPTCHA_SITE_KEY` in `env/*.json`. Web App Check stays off while it is empty.
  - Debug builds use the debug provider: register the debug token printed in logcat for each dev device.
  - Watch App Check metrics for a week of real traffic, then **Enforce** for Cloud Firestore and Authentication.
- [ ] Crashlytics: open the Crashlytics page once so the project is enabled.

## 3. Signing (once)

- [ ] Create an upload key (keep the file and passwords out of the repo, in a password manager):
      `keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
- [ ] Create `android/key.properties` (gitignored):
      ```
      storePassword=...
      keyPassword=...
      keyAlias=upload
      storeFile=C:/path/to/upload-keystore.jks
      ```
      Without this file, release builds are signed with the debug key and Gradle prints a warning; Play rejects those uploads.
- [ ] Enrol in **Play App Signing** when creating the app in Play Console.

## 4. Every release

- [ ] Bump `version:` in `pubspec.yaml` (the build number after `+` must increase every upload).
- [ ] CI is green on `main` (analyze, tests, game-rule tests on VM and Chrome, Firestore rules tests, APK and web builds).
- [ ] Deploy security rules and indexes **before** shipping clients that depend on them: `firebase deploy --only firestore`.
- [ ] Build the bundle:
      `powershell scripts/flutter_env.ps1 -Action appbundle -AppEnv PROD -Mode release`
      (obfuscated; Dart symbols go to `build/symbols/prod`).
- [ ] Upload Dart symbols so Crashlytics can decode stack traces:
      `firebase crashlytics:symbols:upload --app=1:900943292419:android:3977f78fbcacc311400636 build/symbols/prod`
      Keep `build/symbols/prod` for each released version.
- [ ] Smoke-test the release build on a real device:
  - first launch in airplane mode shows the welcome flow, then Today, as a guest; an existing user with data goes straight to Today;
  - a reminder set two minutes ahead arrives at local time, including after a reboot;
  - the notification permission is only asked when a reminder is set;
  - Google sign-in works, and a guest's data is kept after signing in;
  - sign out, then sign in again: data comes back;
  - delete account removes the account (check Firebase Console);
  - a level-up shows the level-up sheet once, and a rank-up shows the full celebration; neither replays after a restart or on a second device;
  - Pip's Grove, Pip Hop, Firefly Catch, Leaf Glide, Lantern Echo and Breathe run smoothly, pause and resume, and the grove's rewarded plays follow finished daily quests (up to 3);
  - with Sound on, effects play (the first one too) and stay quiet with Sound off; haptics follow their switch;
  - with the system's reduce-motion setting on, celebrations and games use their calm fallbacks;
  - two devices on one account: a purchase or rewarded play made offline on both settles to the same motes balance after syncing.
- [ ] Upload `build/app/outputs/bundle/release/app-release.aab` to the internal testing track, then promote.
- [ ] Web: `powershell scripts/flutter_env.ps1 -Action web -AppEnv PROD -Mode release`, then `firebase deploy --only hosting`.

## 5. Play Console listing and policy forms (once, then keep current)

- [ ] **Privacy policy URL**: `https://leveling-solo-2685a.web.app/privacy.html` (static page generated from `assets/legal/privacy_policy.md` by `dart run tool/generate_privacy_html.dart`; CI fails if it is stale).
- [ ] Replace the contact email in `assets/legal/privacy_policy.md` (`privacy@justunknown.dev` is a placeholder) with a monitored address, regenerate the page and have the policy reviewed.
- [ ] **Account deletion URL** (Data safety): `https://leveling-solo-2685a.web.app/account/delete`. Users sign in there and delete; the policy also offers deletion by email.
- [ ] **Data safety** form: see [play-store/data-safety.md](play-store/data-safety.md).
- [ ] **Health apps declaration**: the app has nutrition logging and activity tracking. It does not use Health Connect, sensors or medical features.
- [ ] **Financial features declaration**: personal budgeting and expense tracking only (no payments, loans, banking, trading or crypto).
- [ ] **Target audience**: 13+ (not designed for children). **Ads**: none. **App access**: no login needed (guest mode).
- [ ] **Content rating** questionnaire.
- [ ] Store listing: name "Leveling Solo", icon, feature graphic, phone screenshots.
