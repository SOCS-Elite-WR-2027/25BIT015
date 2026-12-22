-- Festivo database schema (PostgreSQL / Supabase)
-- Run in the Supabase SQL editor. See DATABASE_SETUP.md.
--
-- Content tables are public-read; user tables are protected by Row Level
-- Security and scoped to auth.uid(). Never put API keys in this file.

-- ============================================================
-- PROFILES (1:1 with auth.users)
-- ============================================================
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text,
  avatar_url text,
  locale text not null default 'en',
  theme_pref text not null default 'light',
  location text,
  onboarded_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Auto-create a profile row when a user signs up
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, display_name, locale)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'display_name', split_part(new.email, '@', 1)),
    'en'
  );
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ============================================================
-- FESTIVAL CATEGORIES (public read)
-- ============================================================
create table if not exists public.festival_categories (
  id text primary key,
  slug text not null unique,
  name_en text not null,
  name_ta text not null,
  description text,
  icon text,
  sort_order int not null default 0
);

alter table public.festival_categories enable row level security;
create policy "categories are publicly readable"
  on public.festival_categories for select
  using (true);

-- ============================================================
-- FESTIVALS (public read)
-- ============================================================
create table if not exists public.festivals (
  id text primary key,
  category_id text not null references public.festival_categories (id),
  slug text not null unique,
  name_en text not null,
  name_ta text not null,
  short_description text,
  introduction text,
  significance text,
  historical_background text,
  region text,
  image_url text,
  is_featured boolean not null default false,
  -- Approximate date fields: many festivals are lunar and shift yearly.
  approx_month int not null check (approx_month between 1 and 12),
  approx_day int not null check (approx_day between 1 and 31),
  date_label text,
  date_note text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.festivals enable row level security;
create policy "festivals are publicly readable"
  on public.festivals for select
  using (true);

-- ============================================================
-- FESTIVAL TRADITIONS (public read)
-- ============================================================
create table if not exists public.festival_traditions (
  id text primary key,
  festival_id text not null references public.festivals (id) on delete cascade,
  title text not null,
  body text not null,
  type text not null check (type in ('ritual', 'food', 'custom', 'story')),
  sort_order int not null default 0
);

alter table public.festival_traditions enable row level security;
create policy "traditions are publicly readable"
  on public.festival_traditions for select
  using (true);

-- ============================================================
-- FESTIVAL DATES (per-year display dates, public read)
-- ============================================================
create table if not exists public.festival_dates (
  id uuid primary key default gen_random_uuid(),
  festival_id text not null references public.festivals (id) on delete cascade,
  year int not null,
  start_date date not null,
  end_date date,
  tamil_month text,
  notes text,
  unique (festival_id, year)
);

alter table public.festival_dates enable row level security;
create policy "festival dates are publicly readable"
  on public.festival_dates for select
  using (true);

-- ============================================================
-- FAVORITES (user-owned)
-- ============================================================
create table if not exists public.favorites (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  festival_id text not null references public.festivals (id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (user_id, festival_id)
);

alter table public.favorites enable row level security;
create policy "users manage their own favorites"
  on public.favorites for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ============================================================
-- FESTIVAL PLANS (user-owned)
-- ============================================================
create table if not exists public.festival_plans (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  festival_id text references public.festivals (id) on delete set null,
  title text not null,
  plan_date date,
  notes text,
  status text not null default 'active' check (status in ('active', 'done', 'archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.festival_plans enable row level security;
create policy "users manage their own plans"
  on public.festival_plans for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ============================================================
-- PLANNER TASKS (checklist items, user-owned via plan)
-- ============================================================
create table if not exists public.planner_tasks (
  id uuid primary key default gen_random_uuid(),
  plan_id uuid not null references public.festival_plans (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  title text not null,
  is_done boolean not null default false,
  due_at timestamptz,
  reminder_at timestamptz,
  sort_order int not null default 0,
  created_at timestamptz not null default now()
);

alter table public.planner_tasks enable row level security;
create policy "users manage their own tasks"
  on public.planner_tasks for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ============================================================
-- NOTIFICATIONS (in-app reminder records, user-owned)
-- ============================================================
create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  type text not null default 'festival_reminder',
  title text not null,
  body text,
  schedule_at timestamptz,
  related_festival_id text references public.festivals (id) on delete set null,
  related_plan_id uuid references public.festival_plans (id) on delete set null,
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.notifications enable row level security;
create policy "users manage their own notifications"
  on public.notifications for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ============================================================
-- Updated-at trigger helper
-- ============================================================
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists festivals_updated_at on public.festivals;
create trigger festivals_updated_at before update on public.festivals
  for each row execute function public.set_updated_at();

drop trigger if exists profiles_updated_at on public.profiles;
create trigger profiles_updated_at before update on public.profiles
  for each row execute function public.set_updated_at();

drop trigger if exists plans_updated_at on public.festival_plans;
create trigger plans_updated_at before update on public.festival_plans
  for each row execute function public.set_updated_at();
