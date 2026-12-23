# Festivo

> **Student repository — Bathri Prasath TK — 25BIT015** (`SOCS-Elite-WR-2027/25BIT015`)

**Explore Tamil Culture. Celebrate Every Tradition.**

Festivo is a modern Tamil cultural and festival discovery mobile application built with **Flutter**, **Dart**, **Material 3**, **Riverpod**, **GoRouter**, **Supabase**, and **Flutter Local Notifications**.

## Features

- **Design System & Localization**: Material 3 light and dark themes using the Festivo palette (`#701C32` maroon, `#D6A64F` antique gold, `#FFF9F0` warm ivory), Tamil-compatible font fallback (`Noto Sans Tamil`), and full English / Tamil (`en` / `ta`) switching.
- **Login-free launch**: the app opens straight into the Festivo Home screen — no sign-up, sign-in, password reset, guest gate or authentication of any kind. Every public feature is available immediately.
- **Home Dashboard**: Festivo branding, festival search shortcut, greeting, featured festival banner, upcoming & popular festivals, 6 festival categories, cultural facts, and quick actions (search, planner, calendar).
- **Explore & Discovery**: Search in **Tamil** and **English**, filter by category, month, and region, sort by upcoming / popular / A–Z, favorites, and load-more pagination across **14 Tamil festivals**.
- **Cultural Encyclopedia**: Complete festival detail pages covering introduction, significance, history, customs, rituals, foods, regional variations, celebration guide, facts, related festivals, share sheet, and special 4-day breakdown for **Pongal** (`Bhogi`, `Thai`, `Mattu`, `Kaanum`) + cooking, sugarcane, and kolam highlights, plus full **Deepavali** guidance.
- **Festival Planner & Checklists**: Create plans from festival templates (including required default **Pongal** 8-task and **Deepavali** 6-task checklists) or custom checklists. Add/edit/toggle/delete tasks, manage shopping lists, and track total/completed/pending tasks and percentage progress.
- **Calendar & Local Notifications**: Monthly & weekly calendar views, festival date highlights, personal activities CRUD, `Asia/Kolkata` timezone reminders (7 days, 3 days, 1 day before, or custom), Android 13+ notification permission flow, and duplicate-safe deterministic notification IDs.
- **Guest Profile & Settings**: Favourites and saved-plan counters, language (English / Tamil), light/dark/system theme, notification preferences, privacy information and about section — all local, no account required.

> **Removed in 1.1.0:** login/signup, forgot/reset password, guest-gate onboarding, logout,
> the Festivo AI chatbot screen and its Gemini/Edge-Function client integration. No API secrets
> are bundled in the app. Supabase database structures and server-side functions are untouched.

## Release Artifacts

Verified build outputs live in `apk/`. All were produced by `flutter build ... --release` from
`Source-Code/` with `flutter analyze` clean and `flutter test` passing (11/11).

| Artifact | Size | ABI | versionCode | Use |
|---|---:|---|---|---|
| `apk/Festivo-1.1.0.apk` | 56.5 MB | arm64-v8a + armeabi-v7a + x86_64 | 2 | Universal sideload build (current) |
| `apk/Festivo-1.1.0.aab` | 55.0 MB | all (Play delivers per-device) | 2 | Google Play upload (current) |
| `apk/Festivo-1.0.0.apk` | 56.0 MB | arm64-v8a + armeabi-v7a + x86_64 | 1 | Previous universal build (preserved) |
| `apk/Festivo-1.0.0-arm64-v8a.apk` | 20.1 MB | arm64-v8a only | 2001 | Previous 64-bit build (preserved) |
| `apk/Festivo-1.0.0-armeabi-v7a.apk` | 18.0 MB | armeabi-v7a only | 1001 | Previous 32-bit build (preserved) |
| `apk/Festivo-1.0.0.aab` | 54.6 MB | all (Play delivers per-device) | 1 | Previous Play upload (preserved) |

Package ID for every artifact: `com.festivo.app`, `versionName 1.1.0` (1.0.0 for the preserved
previous builds), `minSdk 24`, `targetSdk 36`.

**Signing:** the current artifacts are signed with the Android **debug** certificate (no
`android/key.properties` present). Production publishing requires a release keystore — follow
[RELEASE_SIGNING.md](RELEASE_SIGNING.md). Switching signers requires an uninstall + reinstall.

## Production Readiness

Verified in this build:

- `flutter analyze` → no issues; `flutter test` → 11/11 (seed integrity, localization, planner
  math, notification IDs, splash → home → 5-tab navigation, festival detail, plus a
  login-free/AI-free cleanup group asserting routes, guest settings and language switching).
- Navigation: all 10 routes in `lib/router/app_router.dart` are reachable and every
  `context.go` / `context.push` target resolves — no `/auth`, `/ai`, `/onboarding` or
  `/edit-profile` routes remain.
- Localization: 125 `AppStrings` keys, each with both `en` and `ta` values; no missing or
  duplicate keys. Festival names, encyclopedia copy and notification text are bilingual.
- Offline feature set (works with no backend): 14 festivals, 6 categories, search in both
  languages, filters/sort/pagination, detail pages, calendar, planner, checklists, shopping
  lists, favourites, theme, language, local notifications.
- Android package config: `com.festivo.app`, adaptive launcher icons, launch/normal themes,
  notification boot receivers, core-library desugaring for `flutter_local_notifications`.
- Binary scan of the shipped `libapp.so`: no AI, chatbot, auth, Gemini or API-key strings;
  guest-profile, search and Tamil UI strings confirmed present.

Remaining limitations are documented in [IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md)
("Known limitations") — read that before publishing.

## Project Structure

```
Common-Template/
├── Source-Code/              # Flutter Android application (100% Dart)
│   ├── lib/
│   │   ├── core/             # Config, theme, colors
│   │   ├── data/             # Models & 14-festival seed encyclopedia
│   │   ├── features/         # Splash, Home, Explore, Detail, Calendar, Planner, Profile
│   │   ├── l10n/             # English / Tamil AppStrings
│   │   ├── providers/        # Riverpod state management
│   │   ├── router/           # GoRouter + 5-tab StatefulShellRoute
│   │   ├── services/         # Local storage, Supabase, Notifications
│   │   ├── shared/widgets/   # Reusable Material 3 components
│   │   └── main.dart
│   ├── test/                 # Unit & widget tests
│   └── android/              # Android config (com.festivo.app, icons, splash, desugaring)
├── supabase/
│   ├── migrations/           # 001_init.sql & 002_complete_schema.sql (13 tables + RLS + indexes)
│   ├── seed.sql              # Categories + 14 Tamil festivals seed SQL
│   └── functions/festivo-ai/ # Legacy server-side Gemini Edge Function (unused by the app)
├── apk/                      # Built release artifacts (Festivo-1.1.0.apk, Festivo-1.1.0.aab)
└── expo-backup/              # Preserved backup of the original Expo app (gitignored)
```

## Quick Start

```powershell
cd "Source-Code"
flutter pub get
flutter analyze
flutter test
flutter run
```

See:
- [BUILD_INSTRUCTIONS.md](BUILD_INSTRUCTIONS.md) for building and installing the Android APK / AAB.
- [RELEASE_SIGNING.md](RELEASE_SIGNING.md) for creating and verifying a secure release keystore.
- [ENVIRONMENT_SETUP.md](ENVIRONMENT_SETUP.md) for Supabase `--dart-include` configuration (the
  Gemini Edge Function reference is legacy — the app no longer calls it).
- [DATABASE_SETUP.md](DATABASE_SETUP.md) for applying SQL migrations and RLS policies.
- [IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md) for milestone status and architecture notes.
