# Play Console: Data safety answers

What the app actually collects, for filling in the Data safety form. Keep this in step with the code and with [the privacy policy](../../assets/legal/privacy_policy.md). Before submitting, compare the Firebase rows with Google's current guide, "Prepare for Google Play's data safety section" in the Firebase docs, since SDK behaviour can change between versions.

"Collected" means the data leaves the device. Data kept only on the device (encrypted) does not need declaring. Firebase is a service provider acting on our behalf, so sending data to it is **not** "sharing".

## Overview questions

| Question | Answer |
|---|---|
| Does the app collect or share any of the required user data types? | Yes |
| Is all user data encrypted in transit? | Yes (TLS to Firebase) |
| Do you provide a way for users to request that their data is deleted? | Yes: in the app (Profile, Account & sync, Delete account) and on the web at `/account/delete` |
| Data shared with third parties | None |

## Data types collected

| Category | Data type | Source in the app | Required or optional | Purposes |
|---|---|---|---|---|
| Personal info | Email address | Email or Google account sign-in (Firebase Auth) | Optional (guests have none) | Account management |
| Personal info | Name | Google Sign-In profile name (Firebase Auth) | Optional | Account management |
| Personal info | User IDs | Firebase user id (also for anonymous guests), owner of every synced record | Required when cloud backup is available | App functionality, Account management |
| Financial info | Other financial info | Transactions, budgets, savings goals, onboarding income and balance | Optional (finance feature) | App functionality |
| Health and fitness | Health info | Food entries: name, amount, calories, protein, carbs, fat, fibre, meal; custom foods (name, values per 100 g, portion sizes); saved meals (name, items); meal plan (planned foods per meal), saved week plans, grocery list (ticked lines, own items); diet preference; daily targets | Optional (health feature) | App functionality |
| Health and fitness | Fitness info | Activity logs: type and duration | Optional (health feature) | App functionality |
| App activity | Other user-generated content | Habits, habit completions, quests, milestones, XP entries; companion name, the name Pip uses, focus areas, chosen title | Optional | App functionality |
| App activity | App interactions | Mini-game results (game, date, score), motes earned, achievements, cosmetic items unlocked (in-app motes only, no real money) | Optional | App functionality |
| App info and performance | Crash logs | Firebase Crashlytics (Android release builds) | Required | App functionality (fixing bugs), Analytics |
| App info and performance | Diagnostics | Crashlytics device model, OS version, memory state at crash | Required | App functionality, Analytics |
| Device or other IDs | Device or other IDs | Crashlytics installation id; App Check (Play Integrity) attestation | Required | App functionality, Fraud prevention, security and compliance |

For each collected type the form also asks:

- **Is this data processed ephemerally?** No for the user data (it is stored in Firestore). Crash data is retained by Crashlytics for 90 days.
- **Can users choose whether it is collected?** Mark the finance, health and user-generated content types as optional. Account email and name are optional because the app works fully as a guest.

## Not collected

Location (the currency comes from the device locale), contacts, photos and files, messages, audio, calendar, web browsing history, advertising ID, installed apps, payment information.

## Notes

- Local notifications are scheduled on the device and send nothing.
- Motes and the shop are an in-app reward loop: nothing is sold for money, so there is no payment information and no in-app purchase declaration. Theme, sound and haptics settings, the best Pip Hop score and which boss hits were already shown stay on the device.
- If crash reporting later gets an opt-out switch, change Crash logs and Diagnostics to optional.
- Social features planned for a later build (public profile, leaderboards) will add "shared with other users" items: display name, level, XP. Health and finance data stay private. Update this file and the policy before shipping them.
