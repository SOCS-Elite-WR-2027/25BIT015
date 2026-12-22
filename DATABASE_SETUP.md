# Festivo Database Setup (PostgreSQL / Supabase)

Festivo uses Supabase (PostgreSQL + Row Level Security). All festival content tables are **public-read**, while user-owned tables are strictly isolated per user using `auth.uid()`.

## Included Migrations

Run these SQL scripts in order inside the **Supabase Dashboard → SQL Editor**:

1. `supabase/migrations/001_init.sql` — Base schema (`profiles`, `festival_categories`, `festivals`, `festival_traditions`, `festival_dates`, `favorites`, `festival_plans`, `planner_tasks`, `notifications`) + `updated_at` triggers.
2. `supabase/migrations/002_complete_schema.sql` — Complete 13-table schema expansion adding `user_profiles` (with `state`, `district`, `locale`, `theme_pref`), `festival_rituals`, `festival_foods`, `festival_activities`, `user_favorites`, `shopping_items`, `notification_preferences`, plus foreign keys, RLS policies, and performance indexes.
3. `supabase/seed.sql` — Seeds the 6 categories and all 14 Tamil festivals (`ON CONFLICT DO NOTHING`, safe to re-run).

## Core 13 Tables

| Table | Access | Purpose |
|---|---|---|
| `user_profiles` | Owner (`auth.uid() = id`) | Name, email, avatar, language (`en`/`ta`), state, district, theme |
| `festival_categories` | Public read | 6 discovery categories |
| `festivals` | Public read | 14+ Tamil festivals with descriptions & approximate dates |
| `festival_dates` | Public read | Per-year Gregorian mappings & Tamil month notes |
| `festival_traditions` | Public read | Traditions, stories, customs |
| `festival_rituals` | Public read | Festival ritual steps & timings |
| `festival_foods` | Public read | Traditional sweet & savoury foods |
| `festival_activities` | Public read | Celebration activities |
| `user_favorites` | Owner (`auth.uid() = user_id`) | Saved favorite festivals |
| `festival_plans` | Owner (`auth.uid() = user_id`) | User celebration plans |
| `planner_tasks` | Owner (`auth.uid() = user_id`) | Checklist tasks per plan |
| `shopping_items` | Owner (`auth.uid() = user_id`) | Shopping items per plan |
| `notification_preferences` | Owner (`auth.uid() = user_id`) | 7d/3d/1d lead times, reminder time, timezone (`Asia/Kolkata`) |

## Security Rules

- **Never** commit service-role keys or database passwords.
- **Never** bypass Row Level Security from client code.
- Offline mode works from bundled Dart seed data in `Source-Code/lib/data/seed/` whenever Supabase credentials are not supplied.
