# IMPLEMENTATION_PLAN.md — Festivo (Flutter)

## Status Summary

| Milestone | Scope | Status |
|---|---|---|
| **M0** | Flutter migration bootstrap, SDK setup, Expo backup (`expo-backup/`) | Done |
| **M1** | Design system (`#701C32` / `#D6A64F` / `#FFF9F0`), Light/Dark themes, Tamil font fallback, Splash, reusable widgets, 5-tab bottom navigation | Done (Onboarding **removed in v1.1.0** — app opens straight into Home) |
| **M2** | 13-table SQL migrations (`001_init.sql` + `002_complete_schema.sql`), RLS, indexes, `seed.sql` | SQL done and preserved (Supabase Auth UI **removed in v1.1.0**) |
| **M3** | Home dashboard + Explore discovery across **6 categories** & **14 Tamil festivals**, Tamil/English search, category/month/region filters, sorting, pagination | Done |
| **M4** | Festival Details & Cultural Encyclopedia (including Pongal 4 days + cooking/sugarcane/kolam & Deepavali sweets/snacks/customs/regional), share, favorites, add to planner, reminders, related festivals | Done |
| **M5** | Festival Planner & Checklists (Pongal 8-item & Deepavali 6-item defaults + custom checklists), task CRUD, shopping list CRUD, progress stats | Done |
| **M6** | Calendar (month + week views, personal activities) & `flutter_local_notifications` (`Asia/Kolkata`, 7d/3d/1d/custom, deterministic IDs, Android 13+ permissions, boot receiver) | Done + **2026-12-22 fix pass**: calendar opens on today, month arrows normalise Dec↔Jan, year-accurate date labels, Add Activity FAB cleared of the tab bar |
| **M7** | Festivo AI Cultural Companion (removed in v1.1.0 — no chatbot, no Gemini client; server-side function left untouched as legacy) | **Removed** |
| **M8** | Guest Profile, Favorites, persistent Settings (English/Tamil, Light/Dark/System, reminder preferences, privacy, about) | Done + **2026-12-22 fix pass**: "Guest Explorer" replaced by a simple local editable profile (name, DOB, gender, preferred language) stored on-device |
| **M9** | Testing, QA fixes, Android launcher icons/splash/desugaring, release APK & AAB build | Done (`flutter analyze` clean, 29/29 tests pass, `apk/Festivo-1.1.0.apk` + `.aab` rebuilt 2026-12-22 from `com.festivo.app` v1.1.0) |

## Technology Stack

- **Flutter 3.50.3** / **Dart 3.14.3** / **Material 3**
- **Riverpod 2.6.1** (state management)
- **GoRouter 16.3.0** (navigation with `StatefulShellRoute.indexedStack`)
- **Supabase Flutter 2.18.5** (SDK initialized when configured; no auth/AI flows remain in the UI)
- **flutter_local_notifications 19.5.0** + **timezone 0.10.1** (`Asia/Kolkata`)
- **shared_preferences 2.5+** (offline-first persistence)
- **share_plus 11+** (festival sharing)

## Preserved Assets & Backup

- Original Expo project is preserved untouched in `expo-backup/` (gitignored).
- App icons generated from `Source-Code/assets/images/icon.png` and `android-icon-foreground.png`.

---

# Scoped fix pass (2026-12-22)

Four scoped fixes, all verified with `flutter pub get`, `flutter analyze` (0 issues),
`flutter test` (29/29), `flutter build apk --release` and `flutter build appbundle --release`.
No device/emulator was available, so behaviour was verified through unit and widget tests
(including a 390×844 viewport geometry test).

## 1. Calendar year synchronisation

- **Single clock:** `lib/core/utils/app_time.dart` — `AppTime.now()` / `AppTime.today()`
  (Asia/Kolkata via the `timezone` package) plus a clamped `daysBetween()`. Used by the
  calendar, Home countdown/greeting, Explore sort, planner plan creation and providers, so
  every date in the app agrees about "today".
- **Calendar opens on today** instead of the seed year: `_focusedMonth` / `_selectedDate`
  are initialised from `AppTime.now()` in `initState` (`calendar_screen.dart`).
- **Month arrows normalise December ↔ January** through `_shiftMonthAnchor()`
  (`total = year*12 + (month-1) + delta`), and `_dateInMonth()` clamps the selected day into
  the new month, so the header, grid and highlighted date can never disagree after a
  year-boundary tap. Week view is unchanged.
- **Year-accurate labels:** seed labels carry `2026`, but a festival that occurs in 2027
  must say 2027. `Festival.dateLabelForYear()` / `dateNoteForYear()` + `kSeedFestivalYear`
  / `reyear()` rewrite the displayed year at render time; `festivalDateLabel(festival)` is
  the one-call helper. Calendar cards, Home featured banner, festival detail (share text,
  hero, date row, plan title), planner title/hint and notification bodies all use it.
- `approximateDateNote` / `planTitleHint` are now `{year}` placeholders with
  `approximateDateNoteForYear(year)` / `planTitleHintForYear(year)`.

## 2. Add Activity button overlap

- The calendar `Scaffold` already sits above the 5-tab `NavigationBar`; the body is now
  wrapped in `SafeArea(top: false)` and the `ListView` bottom padding went `96 → 144`
  (`calendar_screen.dart:111-114`), so the final festival card scrolls fully clear of the FAB.
- Verified by a widget test at 390×844: FAB rect vs `NavigationBar` rect do not intersect
  (`FAB bottom ≤ nav top`), and after scrolling to the true end of the list the last
  `FestivoCard` ends above the FAB. The FAB still opens the Add-Activity dialog.

## 3. Local editable profile (replaces "Guest Explorer")

- `UserProfile` model (`name`, `dateOfBirth?`, `gender`, `language`) persisted as JSON under
  the `festivo_profile` key by `LocalStorageService.getProfile()/saveProfile()`.
- `profileProvider` + `ProfileNotifier.save()` reject an empty/whitespace name and write on
  every save; the widget survives restarts (tested).
- `profile_screen.dart` keeps the existing favourites/plans/settings list and adds a profile
  card (avatar initial, name, details subtitle, edit affordance) plus a full-width
  **Edit profile** dialog: required name, optional date of birth (date picker, clearable),
  gender dropdown, preferred language `SegmentedButton`, Cancel/Save. The dialog is a
  stateful widget so its `TextEditingController` is disposed with the dialog state.
- The preferred language is stored only — Settings remains the single place that switches
  the app locale (no behaviour change there).
- `guestMode` string/getter removed; 13 new bilingual profile strings added. No login,
  signup, password, Supabase or backend call anywhere in the flow.

## 4. Festival countdown corrections

- `nextOccurrenceOf()` is window-aware: `FestivalDate` start/end month-days are re-anchored
  to the target year (`nextOccurrenceWindowOf`), so a multi-day festival (Pongal 14–17 Jan)
  is reported with its full window and counts as **ongoing → 0 days**, never negative.
- After the window ends the festival rolls to the next year (Pongal on 20 Jan 2027 →
  14 Jan 2028); `upcomingFestivalsFrom()` sorts ascending by next occurrence and never
  returns a finished festival.
- `daysBetween()` clamps negatives to 0, so no countdown can show a minus value.

### Test coverage added (18 new tests)

| File | Tests | Covers |
|---|---:|---|
| `test/festival_dates_test.dart` | 11 | clamped `daysBetween`, year-rewritten labels, Dec→Jan roll, finished-festival rule, month-anchor arithmetic, multi-day window, no-negative sweep over every 3rd day of the year, chronological order, 0/positive countdowns |
| `test/calendar_ui_test.dart` | 4 | month-arrow header/grid/selected-date sync across the year boundary, shared-clock labels + countdown badge, FAB vs navigation-bar geometry, Add Activity dialog still works |
| `test/profile_test.dart` | 3 | placeholder instead of Guest Explorer, empty-name validation + save + persistence, survival across an app restart |
| `test/widget_test.dart` | updated | smoke test now expects `Add your name` instead of `Guest Explorer` |

---

# Final Functionality Audit (v1.1.0)

Method: static code audit of `lib/`, `android/`, `supabase/` plus
`flutter pub get` / `flutter analyze` / `flutter test` / release builds.
**No Android device or emulator is available in this environment, so nothing below is
based on on-device or emulator execution.**

> **v1.1.0 changes:** login/signup, forgot/reset password, guest-gate onboarding, logout,
> edit profile and the entire Festivo AI chatbot (screen, service, strings, storage keys)
> were **removed**. The app launches directly into Home. Supabase database structures and the
> server-side `festivo-ai` function are untouched but unused by the client.

## A. Navigation & screen flows — PASS

Router: `lib/router/app_router.dart` (GoRouter, `initialLocation: /splash`), 10 route paths.

| Flow | Route(s) | Result |
|---|---|---|
| Cold start → splash (1.4 s) | `/splash` → `/home` | PASS — no onboarding, no auth gate |
| 5-tab shell (state preserved per tab) | `/home` `/explore` `/calendar` `/planner` `/profile` | PASS — `StatefulShellRoute.indexedStack` |
| Festival card → detail (from home, explore, calendar, favorites) | `/festival/:id` | PASS |
| Detail → related festival → detail | `/festival/:id` → `/festival/:id` | PASS |
| Detail → plan after "add to planner" | `/festival/:id` → `/plan/:id` | PASS |
| Planner list → plan detail | `/plan/:id` | PASS |
| Home search tile / top-right icon → explore | `/explore` | PASS |
| Quick actions → search / calendar / explore | `/explore` `/calendar` `/explore?category=` | PASS |
| Profile → settings / favorites / planner / privacy | `/settings` `/favorites` `/planner` | PASS |
| Unknown festival/plan id | detail screens render an empty-state message | PASS (no crash) |

No `/auth`, `/ai`, `/onboarding` or `/edit-profile` routes remain; every `context.go` /
`context.push` call site resolves to a defined route. No dead ends: every pushed screen has a
back affordance or shell tab.

## B. Localization (English / Tamil) — PASS with gaps

- `lib/l10n/app_strings.dart`: **136 table keys ↔ 136 `t()` lookups** (138 getters in
  total — `lang` and `appName` are computed), zero missing keys,
  zero duplicate keys, **every key has both `en` and `ta`** (verified programmatically).
  `AppStrings.t()` falls back
  `ta → en → key`, so a missing translation can never throw.
  Year-aware helpers `approximateDateNoteForYear(year)` / `planTitleHintForYear(year)`
  render the `{year}` placeholders for the occurrence year.
- Locale is persisted (`festivo_locale`) and applied through `localeProvider` →
  `MaterialApp.router(locale:)` with `supportedLocales: [en, ta]`.
- Bilingual by data model: festival `nameEn`/`nameTa`, encyclopedia sections, Pongal
  4-day titles, and scheduled notification title/body all switch on `lang`.
- `flutter test` asserts `en.navHome == 'Home'`, a Tamil nav label and a Tamil
  onboarding body — all passing.
- **Gap (unlocalized user-facing strings, English only):**
  - `settings_screen.dart` — `Timezone: …`, `7 days before`, `3 days before`,
    `1 day before`, privacy subtitle.
  - `calendar_screen.dart` — reminder SnackBars (`Notification permission denied.`,
    `No future reminders scheduled…`, `Scheduled N reminder(s)…`),
    `Add Activity` FAB, dialog `Cancel` / `Save` / `Activity title` /
    `Notes (optional)` / `e.g. Visit Madurai temple`, `Timezone: Asia/Kolkata • …`.
  - `festival_detail_screen.dart` — reminder SnackBar messages.
  - `explore_screen.dart` — `Load more festivals`.
  - `planner_screen.dart` / `plan_detail_screen.dart` — `Notes (optional)`,
    `This plan may have been deleted.`
  - `festivo_widgets.dart` — `Clear search`.
  - `kMonthNames` (month filter, calendar header) and weekday letters `M T W T F S S`
    are English-only.
  - Brand strings (`Festivo`, Tamil splash tagline) are intentionally untranslated.

## C. Festival discovery, details, calendar, planner — PASS

- **Seed data:** 14 festivals (7 + 7 across `festivals_part1/2`), 6 categories,
  unique IDs, `relatedIds` all resolve, both name fields non-empty — asserted in tests.
- **Discovery:** Tamil + English substring search across name/description/foods/region,
  category + month + region filters, 3 sort modes (upcoming / popular / A–Z),
  10-at-a-time pagination with "Load more". Empty state offers *Clear filters*.
- **Detail:** introduction, significance, history, customs, rituals, foods, regional
  variations, celebration guide, interesting facts, related festivals, share, favourite
  toggle, add-to-planner, set-reminder, plus the Pongal 4-day breakdown and Deepavali
  sections. Lunar-date disclaimer shown (`approximateDateNoteForYear`, occurrence year).
- **Calendar:** month + week grids, festival markers, personal-activity CRUD,
  per-date festival list with a one-tap reminder button, upcoming list (next 8).
  Opens on today's date in Asia/Kolkata; month navigation is year-safe; the upcoming list
  shows the occurrence year on every date label and a clamped countdown badge
  (`Today` / `Nd`) computed with `daysBetween()` — the same maths Home uses.
- **Countdowns:** `nextOccurrenceOf()` re-anchors the seed start/end month-days to the
  current year, keeps multi-day windows intact (Pongal 14–17 Jan), reports ongoing
  festivals as 0 days, rolls finished festivals into the next year and never returns a
  negative value.
- **Planner:** create plan (festival template or custom), default checklists
  (Pongal 8, Deepavali 6, generic), task add/edit/toggle/delete, shopping-list
  add/toggle/delete, total/completed/pending/percentage stats, plan delete with
  confirmation. `plan_detail` and `plan completion` maths are covered by tests.

## D. Checklist persistence & user preferences — PASS

All state is written through `lib/services/local_storage_service.dart` to
`SharedPreferences` on **every mutation** (not just on dispose):

| Key | Contents |
|---|---|
| `festivo_theme_mode` | `light` / `dark` / `system` |
| `festivo_locale` | `en` / `ta` |
| `festivo_favorites` | favourite festival IDs |
| `festivo_plans` | plans + tasks + shopping items (JSON) |
| `festivo_personal_activities` | calendar activities (JSON) |
| `festivo_reminder_prefs` | enabled, 7/3/1-day leads, time, timezone |
| `festivo_scheduled_reminders` | festival IDs with queued reminders |
| `festivo_profile` | local profile JSON: name, date of birth, gender, preferred language (added 2026-12-22; never sent anywhere) |

Removed in v1.1.0: `festivo_onboarding_done`, `festivo_ai_chat_history`,
`festivo_local_profile`, `festivo_guest_mode` (the profile is back under the new
`festivo_profile` key — still 100 % on-device, still no account).

JSON decode is wrapped in `try/catch` and degrades to an empty list rather than crashing.
Tested: plan creation → toggle → completion ratio, and preferences round-trip is exercised
indirectly by the widget tests that seed `SharedPreferences` mock values.

## E. Notifications — PASS (code) / not exercised on device

- `flutter_local_notifications` 19.x, channel `festivo_reminders` created at init,
  `Asia/Kolkata` timezone with UTC fallback, `tzdata.initializeTimeZones()`.
- Deterministic IDs `hash(festivalId) * 100 + leadDays` → rescheduling cannot duplicate
  (unit-tested for equality across calls and difference across lead days).
- Lead times 7 / 3 / 1 day from `ReminderPreferences.leadDays`; each schedule cancels the
  existing ID first; past target times are skipped.
- `POST_NOTIFICATIONS` runtime permission requested via
  `requestNotificationsPermission()` on Android 13+; denial returns `-1` and the UI shows
  a permission message.
- `ScheduledNotificationBootReceiver` handles `BOOT_COMPLETED` /
  `MY_PACKAGE_REPLACED` / quickboot, so reminders survive reboot.
- Disabling reminders calls `cancelAll()` and clears stored keys.
- **Not verified:** actual delivery, Doze behaviour, or the permission dialog — no device.

## F. Supabase integration — SDK wired, no UI consumer, NOT CONFIGURED

- `AppConfig` reads `FESTIVO_SUPABASE_URL` / `FESTIVO_SUPABASE_ANON_KEY` from
  `--dart-define`. **Neither was supplied to the shipped build**, so
  `SupabaseService.isReady == false` and the app runs fully offline.
- `SupabaseService.initializeIfConfigured()` is a no-op when unconfigured; the service and
  all SQL/RLS assets are preserved even though the v1.1.0 UI no longer calls the backend
  (auth and AI were the only consumers).
- SQL assets present and untouched: `supabase/migrations/001_init.sql` (8.3 KB),
  `002_complete_schema.sql` (7.2 KB), `seed.sql` (4.4 KB).
- **Missing:** project URL, anon key, applied migrations, and any `.env`/secret file.
  `expo-backup/.env.example` is the only env template in the repo and belongs to the
  preserved Expo app.

## G. Gemini AI integration — REMOVED FROM THE APP (server asset preserved)

- **v1.1.0:** `lib/services/ai_service.dart`, the AI chat screen, AI strings and the
  `festivo_ai_chat_history` storage key were deleted. The shipped binary contains no
  `GEMINI`, `festivo-ai` or chatbot strings (verified by scanning `libapp.so`).
- **Preserved:** `supabase/functions/festivo-ai/index.ts` remains in the repo as a legacy
  server-side asset and is not invoked by any client code.

## H. Android permissions & package configuration — PASS with 1 note

| Item | Value | Assessment |
|---|---|---|
| `namespace` / `applicationId` | `com.festivo.app` | OK — matches `aapt2 dump badging` |
| `versionName` / `versionCode` | `1.1.0` / `2` | OK (splits use Flutter-derived codes) |
| `minSdk` / `targetSdk` / `compileSdk` | 24 / 36 / 36 | OK |
| Permissions | `INTERNET`, `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE`, `SCHEDULE_EXACT_ALARM`, `USE_EXACT_ALARM` | See note below |
| Receivers | `ScheduledNotificationReceiver`, `ScheduledNotificationBootReceiver` (`exported="false"`) | Matches plugin docs |
| Icons | adaptive `mipmap-anydpi-v26` + 5 densities, `#701C32` background | OK |
| Splash | `LaunchTheme`/`NormalTheme` + `launch_background.xml` + `splash_logo.png` | OK |
| Desugaring | `coreLibraryDesugaring` 2.1.5, Java 17 | Required for API 24 + notifications |
| Kotlin | KGP 2.4.20, `jvmTarget 17` | OK (see build warning) |
| Debug manifest | separate `debug/AndroidManifest.xml` | OK — not in release |

**Note:** `USE_EXACT_ALARM` is a *privileged* Play permission restricted to apps whose core
purpose is alarms/timers/calendars, and Festivo schedules with
`AndroidScheduleMode.inexactAllowWhileIdle` — so **neither exact-alarm permission is
needed**. Recommend removing both before Play submission (requires a rebuild).

## I. APK size

| Build | Size | vs. universal |
|---|---:|---:|
| Universal APK (`--release`, v1.1.0, rebuilt 2026-12-22) | 57.8 MB | — |
| Universal APK (v1.0.0, preserved) | 56.0 MB | — |
| `--split-per-abi` arm64-v8a (v1.0.0) | **20.1 MB** | **−65%** |
| `--split-per-abi` armeabi-v7a (v1.0.0) | 18.0 MB | −69% |
| `--split-per-abi` x86_64 (v1.0.0) | 21.4 MB | −63% |
| AAB v1.1.0 (rebuilt 2026-12-22; Play delivers one ABI) | 56.3 MB | n/a |

Composition of the universal APK: native libs ≈ 55.8 MB of 56 MB — three copies of
`libflutter.so` + `libapp.so`. Assets are only 0.6 MB, dex 0.6 MB, resources 0.4 MB.

**Already applied:** ABI splitting (the dominant lever).
**Not applied (needs a device to validate):** `--obfuscate --split-debug-info`, which strips
Dart symbol tables from `libapp.so` (typically a further 15–30 %), and `minifyEnabled` +
`shrinkResources` for the tiny dex. `share_plus` still applies the Kotlin Gradle Plugin —
Flutter emits a forward-compatibility warning, not an error.

## Known limitations

1. **No on-device verification.** No Android device or emulator exists in this environment;
   install, launch, permission dialogs, notification delivery and dark mode were not
   observed running. Only static analysis, unit/widget tests and build outputs were verified.
2. **Debug-signed artifacts.** Production requires a keystore → [RELEASE_SIGNING.md](RELEASE_SIGNING.md).
   Switching signers forces uninstall + reinstall, which wipes local plans/favourites.
3. **Backend not configured (now optional).** v1.1.0 has no sign-in, sign-up, password
   reset, profile sync or AI flow — every screen works offline, so a missing Supabase
   configuration no longer surfaces any notice. See ENVIRONMENT_SETUP.md.
4. **Gemini Edge Function is legacy.** The client no longer calls `festivo-ai`; the server
   function and `GEMINI_API_KEY` secret are unnecessary unless you revive the chatbot.
   SQL migrations are not applied to any project.
5. **~25 user-facing strings are English-only** (listed in section B). Tamil coverage is
   otherwise complete.
6. **Exact-alarm permissions should be dropped** before Play submission (section H).
7. **Lunar dates are approximate for 2026** and must be confirmed against a panchang; the UI
   discloses this.
8. **No cloud backup of local plans** — uninstalling the app deletes planner data,
   favourites and settings (there is no account to restore from).
9. **KGP deprecation warning** from `share_plus` will become a build failure in a future
   Flutter release; watch for a plugin update.
10. **`versionCode` mismatch across artifacts** (2 for 1.1.0 vs 1001/2001/4001 on the
    preserved 1.0.0 splits) is intentional Flutter split behaviour, but only one ABI APK
    should be installed per device.

## Recommended next steps (priority order)

1. Add a release keystore + `key.properties`, rebuild, verify with `apksigner`.
2. Optional: provision Supabase (`001_init.sql` → `002_complete_schema.sql` → `seed.sql`)
   if/when cloud features are reintroduced — nothing in the current UI needs it.
3. Remove `SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM` and rebuild.
4. Localize the ~25 outstanding strings (keys already exist for three of them) and rebuild.
5. Test on a real device/emulator: install, first-run permission prompt, schedule a 1-day
   reminder, reboot, confirm delivery.
6. Optional: rebuild with `--obfuscate --split-debug-info=windows-out/symbols` after step 5.
