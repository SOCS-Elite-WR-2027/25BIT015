-- Festivo complete schema expansion (PostgreSQL / Supabase)
-- Ensures all 13 requested tables exist with foreign keys, indexes, and RLS.
-- Run after 001_init.sql in the Supabase SQL Editor.

-- 1. user_profiles (extends/replaces profiles with state & district)
create table if not exists public.user_profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text,
  email text,
  avatar_url text,
  locale text not null default 'en' check (locale in ('en', 'ta')),
  state text default '',
  district text default '',
  theme_pref text not null default 'light' check (theme_pref in ('light', 'dark', 'system')),
  onboarded_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.user_profiles enable row level security;
drop policy if exists "users read own profile" on public.user_profiles;
create policy "users read own profile"
  on public.user_profiles for select using (auth.uid() = id);
drop policy if exists "users upsert own profile" on public.user_profiles;
create policy "users upsert own profile"
  on public.user_profiles for all
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- Keep user_profiles synced on new sign-up
create or replace function public.handle_new_festivo_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.user_profiles (id, display_name, email, locale)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'display_name', split_part(new.email, '@', 1)),
    new.email,
    'en'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_profile on auth.users;
create trigger on_auth_user_created_profile
  after insert on auth.users
  for each row execute function public.handle_new_festivo_user();

-- 2. festival_rituals (public read)
create table if not exists public.festival_rituals (
  id text primary key,
  festival_id text not null references public.festivals (id) on delete cascade,
  title text not null,
  description text not null,
  timing text,
  sort_order int not null default 0
);
alter table public.festival_rituals enable row level security;
drop policy if exists "rituals are publicly readable" on public.festival_rituals;
create policy "rituals are publicly readable"
  on public.festival_rituals for select using (true);

-- 3. festival_foods (public read)
create table if not exists public.festival_foods (
  id text primary key,
  festival_id text not null references public.festivals (id) on delete cascade,
  name_en text not null,
  name_ta text,
  description text,
  is_sweet boolean not null default false,
  sort_order int not null default 0
);
alter table public.festival_foods enable row level security;
drop policy if exists "foods are publicly readable" on public.festival_foods;
create policy "foods are publicly readable"
  on public.festival_foods for select using (true);

-- 4. festival_activities (public read)
create table if not exists public.festival_activities (
  id text primary key,
  festival_id text not null references public.festivals (id) on delete cascade,
  title text not null,
  description text,
  category text default 'celebration',
  sort_order int not null default 0
);
alter table public.festival_activities enable row level security;
drop policy if exists "activities are publicly readable" on public.festival_activities;
create policy "activities are publicly readable"
  on public.festival_activities for select using (true);

-- 5. user_favorites (user-owned)
create table if not exists public.user_favorites (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  festival_id text not null references public.festivals (id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (user_id, festival_id)
);
alter table public.user_favorites enable row level security;
drop policy if exists "users manage own user_favorites" on public.user_favorites;
create policy "users manage own user_favorites"
  on public.user_favorites for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- 6. shopping_items (user-owned via plan)
create table if not exists public.shopping_items (
  id uuid primary key default gen_random_uuid(),
  plan_id uuid not null references public.festival_plans (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  title text not null,
  is_done boolean not null default false,
  created_at timestamptz not null default now()
);
alter table public.shopping_items enable row level security;
drop policy if exists "users manage own shopping_items" on public.shopping_items;
create policy "users manage own shopping_items"
  on public.shopping_items for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- 7. notification_preferences (user-owned)
create table if not exists public.notification_preferences (
  user_id uuid primary key references auth.users (id) on delete cascade,
  enabled boolean not null default true,
  seven_days_before boolean not null default true,
  three_days_before boolean not null default true,
  one_day_before boolean not null default true,
  reminder_hour int not null default 9 check (reminder_hour between 0 and 23),
  reminder_minute int not null default 0 check (reminder_minute between 0 and 59),
  timezone text not null default 'Asia/Kolkata',
  updated_at timestamptz not null default now()
);
alter table public.notification_preferences enable row level security;
drop policy if exists "users manage own notification_preferences" on public.notification_preferences;
create policy "users manage own notification_preferences"
  on public.notification_preferences for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Performance Indexes
create index if not exists idx_festivals_category on public.festivals (category_id);
create index if not exists idx_festivals_month on public.festivals (approx_month, approx_day);
create index if not exists idx_festival_dates_year on public.festival_dates (year, start_date);
create index if not exists idx_traditions_festival on public.festival_traditions (festival_id);
create index if not exists idx_rituals_festival on public.festival_rituals (festival_id);
create index if not exists idx_foods_festival on public.festival_foods (festival_id);
create index if not exists idx_activities_festival on public.festival_activities (festival_id);
create index if not exists idx_user_favorites_user on public.user_favorites (user_id);
create index if not exists idx_festival_plans_user on public.festival_plans (user_id);
create index if not exists idx_planner_tasks_plan on public.planner_tasks (plan_id);
create index if not exists idx_shopping_items_plan on public.shopping_items (plan_id);

-- Updated-at triggers
drop trigger if exists user_profiles_updated_at on public.user_profiles;
create trigger user_profiles_updated_at before update on public.user_profiles
  for each row execute function public.set_updated_at();

drop trigger if exists notification_prefs_updated_at on public.notification_preferences;
create trigger notification_prefs_updated_at before update on public.notification_preferences
  for each row execute function public.set_updated_at();
