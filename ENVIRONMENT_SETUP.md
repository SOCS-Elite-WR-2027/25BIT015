# Festivo Environment Setup

Festivo never hardcodes API keys or backend secrets inside Flutter source code. Compile-time configuration uses `--dart-define`.

> **As of v1.1.0 the app has no login/signup and no AI chatbot.** Every feature — festival
> discovery, calendar, planner, checklists, notifications, favourites, theme and language —
> runs fully offline on `SharedPreferences`. The Supabase configuration below is **optional**
> and currently only initializes the SDK at startup; no screen calls the backend.

## 1. Public Client Variables (passed at build time)

| Variable | Required for | Notes |
|---|---|---|
| `FESTIVO_SUPABASE_URL` | Optional backend init only | Project URL from Supabase Settings → API (e.g. `https://xxxx.supabase.co`) |
| `FESTIVO_SUPABASE_ANON_KEY` | Optional backend init only | **Public** anon / publishable key ONLY. Never pass a `service_role` key. |

Example run with live backend:

```powershell
cd Source-Code
flutter run `
  --dart-define=FESTIVO_SUPABASE_URL=https://YOUR_PROJECT.supabase.co `
  --dart-define=FESTIVO_SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_KEY
```

### Offline / Unconfigured Behavior (default)

When `FESTIVO_SUPABASE_URL` or `FESTIVO_SUPABASE_ANON_KEY` are omitted:
- All **14 festivals**, cultural encyclopedia, Tamil/English search, calendar, planner, checklists, shopping lists, local notifications, favorites, theme, and language settings work **100% locally** with `SharedPreferences`.
- `SupabaseService.initializeIfConfigured()` skips initialization and the app runs normally — there is no sign-in, sign-up, password-reset or AI flow left to notice a missing backend.

## 2. Supabase project (optional, unchanged)

Database migrations, RLS policies and seed data are untouched — see
[DATABASE_SETUP.md](DATABASE_SETUP.md). The server-side function in
`supabase/functions/festivo-ai/` is **legacy**: the Flutter client no longer invokes it, so
deploying `GEMINI_API_KEY` is unnecessary for the app.
