-- Referee Dashboard schema (per-user, RLS enforced)
-- Run in Supabase SQL editor.
-- Includes a small migration section so existing installs can adapt.

create extension if not exists pgcrypto;

-- =========================
-- MIGRATIONS (best-effort)
-- =========================
do $$
begin
  if not exists (select 1 from information_schema.tables where table_schema='public' and table_name='user_settings') then
    create table public.user_settings (
      user_id uuid primary key,
      home_address text not null,
      home_address_place_id text null,
      home_address_latitude numeric null,
      home_address_longitude numeric null,
      other_work_address text null,
      other_work_address_place_id text null,
      other_work_address_latitude numeric null,
      other_work_address_longitude numeric null,
      default_timezone text null,
      tax_mileage_rate_cents numeric null default 72.5,
      tax_mileage_rates_by_year jsonb not null default '{}'::jsonb,
      weekly_games_email_enabled boolean not null default false,
      onboarding_completed_at timestamptz null,
      calendar_export_token text null,
      tracked_sports jsonb not null default '[]'::jsonb,
      show_game_platform_chips boolean not null default true,
      assigning_platforms jsonb not null default '[]'::jsonb,
      leagues jsonb not null default '[]'::jsonb,
      updated_at timestamptz not null default now()
    );
  end if;

  if exists (select 1 from information_schema.tables where table_schema='public' and table_name='user_settings') then
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='user_settings' and column_name='home_address_place_id') then
      alter table public.user_settings add column home_address_place_id text null;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='user_settings' and column_name='home_address_latitude') then
      alter table public.user_settings add column home_address_latitude numeric null;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='user_settings' and column_name='home_address_longitude') then
      alter table public.user_settings add column home_address_longitude numeric null;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='user_settings' and column_name='other_work_address') then
      alter table public.user_settings add column other_work_address text null;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='user_settings' and column_name='other_work_address_place_id') then
      alter table public.user_settings add column other_work_address_place_id text null;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='user_settings' and column_name='other_work_address_latitude') then
      alter table public.user_settings add column other_work_address_latitude numeric null;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='user_settings' and column_name='other_work_address_longitude') then
      alter table public.user_settings add column other_work_address_longitude numeric null;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='user_settings' and column_name='default_timezone') then
      alter table public.user_settings add column default_timezone text null;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='user_settings' and column_name='tax_mileage_rate_cents') then
      alter table public.user_settings add column tax_mileage_rate_cents numeric null default 72.5;
    end if;
    alter table public.user_settings add column if not exists tax_mileage_rates_by_year jsonb not null default '{}'::jsonb;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='user_settings' and column_name='calendar_export_token') then
      alter table public.user_settings add column calendar_export_token text null;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='user_settings' and column_name='weekly_games_email_enabled') then
      alter table public.user_settings add column weekly_games_email_enabled boolean not null default false;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='user_settings' and column_name='onboarding_completed_at') then
      alter table public.user_settings add column onboarding_completed_at timestamptz null;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='user_settings' and column_name='tracked_sports') then
      alter table public.user_settings add column tracked_sports jsonb not null default '[]'::jsonb;
    end if;
    alter table public.user_settings alter column tracked_sports set default '[]'::jsonb;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='user_settings' and column_name='show_game_platform_chips') then
      alter table public.user_settings add column show_game_platform_chips boolean not null default true;
    end if;
  end if;

  if exists (select 1 from information_schema.tables where table_schema='public' and table_name='games') then
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='games' and column_name='league') then
      alter table public.games add column league text null;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='games' and column_name='location_address') then
      alter table public.games add column location_address text null;
      if exists (select 1 from information_schema.columns where table_schema='public' and table_name='games' and column_name='location_name') then
        execute 'update public.games set location_address = coalesce(location_address, location_name)';
      end if;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='games' and column_name='distance_miles') then
      alter table public.games add column distance_miles numeric null;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='games' and column_name='timezone') then
      alter table public.games add column timezone text null;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='games' and column_name='mileage_origin') then
      alter table public.games add column mileage_origin text not null default 'home';
    end if;

    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='games' and column_name='level_detail') then
      alter table public.games add column level_detail text null;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='games' and column_name='roundtrip_miles') then
      alter table public.games add column roundtrip_miles numeric null;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='games' and column_name='game_fee') then
      alter table public.games add column game_fee numeric null;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='games' and column_name='paid_confirmed') then
      alter table public.games add column paid_confirmed boolean not null default false;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='games' and column_name='paid_date') then
      alter table public.games add column paid_date date null;
    end if;

    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='games' and column_name='platform_confirmations') then
      alter table public.games add column platform_confirmations jsonb not null default '{}'::jsonb;
    end if;
  end if;

  if exists (select 1 from information_schema.tables where table_schema='public' and table_name='calendar_events') then
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='calendar_events' and column_name='platform_confirmations') then
      alter table public.calendar_events add column platform_confirmations jsonb not null default '{}'::jsonb;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='calendar_events' and column_name='location_address') then
      alter table public.calendar_events add column location_address text null;
      if exists (select 1 from information_schema.columns where table_schema='public' and table_name='calendar_events' and column_name='location_name') then
        execute 'update public.calendar_events set location_address = coalesce(location_address, location_name)';
      end if;
    end if;
  end if;

  if not exists (select 1 from information_schema.tables where table_schema='public' and table_name='calendar_feeds') then
    create table public.calendar_feeds (
      id uuid primary key default gen_random_uuid(),
      user_id uuid not null,
      platform text not null,
      name text not null,
      feed_url text not null,
      enabled boolean not null default true,
      sport text null,
      default_league text null,
      import_start_date date null,
      last_synced_at timestamptz null,
      created_at timestamptz not null default now(),
      updated_at timestamptz not null default now()
    );
  end if;

  if exists (select 1 from information_schema.tables where table_schema='public' and table_name='calendar_feeds') then
    if exists (
      select 1
      from pg_constraint
      where conname = 'calendar_feeds_platform_check'
        and conrelid = 'public.calendar_feeds'::regclass
    ) then
      alter table public.calendar_feeds drop constraint calendar_feeds_platform_check;
    end if;
    if exists (
      select 1
      from pg_constraint
      where conname = 'calendar_feeds_sport_check'
        and conrelid = 'public.calendar_feeds'::regclass
    ) then
      alter table public.calendar_feeds drop constraint calendar_feeds_sport_check;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='calendar_feeds' and column_name='import_start_date') then
      alter table public.calendar_feeds add column import_start_date date null;
    end if;
  end if;

  if not exists (select 1 from information_schema.tables where table_schema='public' and table_name='calendar_sync_jobs') then
    create table public.calendar_sync_jobs (
      id uuid primary key default gen_random_uuid(),
      user_id uuid not null,
      feed_id uuid not null,
      feed_name text not null,
      platform text not null,
      trigger text not null,
      status text not null default 'queued',
      priority int not null default 10,
      run_after timestamptz not null default now(),
      attempts int not null default 0,
      max_attempts int not null default 3,
      lease_owner text null,
      lease_expires_at timestamptz null,
      started_at timestamptz null,
      finished_at timestamptz null,
      last_error text null,
      result jsonb not null default '{}'::jsonb,
      created_at timestamptz not null default now(),
      updated_at timestamptz not null default now()
    );
  end if;

  if exists (select 1 from information_schema.tables where table_schema='public' and table_name='requirement_activities') then
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='requirement_activities' and column_name='evidence_storage_path') then
      alter table public.requirement_activities add column evidence_storage_path text null;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='requirement_activities' and column_name='evidence_file_name') then
      alter table public.requirement_activities add column evidence_file_name text null;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='requirement_activities' and column_name='evidence_mime_type') then
      alter table public.requirement_activities add column evidence_mime_type text null;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='requirement_activities' and column_name='evidence_size_bytes') then
      alter table public.requirement_activities add column evidence_size_bytes bigint null;
    end if;
  end if;

  if exists (select 1 from information_schema.tables where table_schema='public' and table_name='expenses') then
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='expenses' and column_name='receipt_storage_path') then
      alter table public.expenses add column receipt_storage_path text null;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='expenses' and column_name='receipt_file_name') then
      alter table public.expenses add column receipt_file_name text null;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='expenses' and column_name='receipt_mime_type') then
      alter table public.expenses add column receipt_mime_type text null;
    end if;
    if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='expenses' and column_name='receipt_size_bytes') then
      alter table public.expenses add column receipt_size_bytes bigint null;
    end if;
  end if;
end $$;

-- =========================
-- TABLES (fresh install)
-- =========================

create table if not exists public.user_settings (
  user_id uuid primary key,
  home_address text not null,
  home_address_place_id text null,
  home_address_latitude numeric null,
  home_address_longitude numeric null,
  other_work_address text null,
  other_work_address_place_id text null,
  other_work_address_latitude numeric null,
  other_work_address_longitude numeric null,
  default_timezone text null,
  tax_mileage_rate_cents numeric null default 72.5,
  tax_mileage_rates_by_year jsonb not null default '{}'::jsonb,
  weekly_games_email_enabled boolean not null default false,
  onboarding_completed_at timestamptz null,
  calendar_export_token text null,
  tracked_sports jsonb not null default '[]'::jsonb,
  show_game_platform_chips boolean not null default true,
  assigning_platforms jsonb not null default '[]'::jsonb,
  leagues jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now()
);

create table if not exists public.user_profiles (
  user_id uuid primary key,
  email text null,
  role text not null default 'user' check (role in ('user','support','admin','owner')),
  subscription_tier text not null default 'free' check (subscription_tier in ('free','pro','premium')),
  subscription_status text not null default 'free' check (subscription_status in ('free','trialing','active','past_due','canceled')),
  stripe_customer_id text null,
  stripe_subscription_id text null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  last_seen_at timestamptz null
);

create table if not exists public.app_events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid null,
  event_type text not null,
  event_source text not null default 'app',
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.beta_access_requests (
  id uuid primary key default gen_random_uuid(),
  email text not null,
  email_normalized text not null unique,
  full_name text not null,
  region text not null,
  sports jsonb not null default '[]'::jsonb,
  platforms jsonb not null default '[]'::jsonb,
  device_preference text not null,
  notes text null,
  status text not null default 'new' check (status in ('new','waitlisted','invited','rejected')),
  admin_notes text null,
  reviewed_by uuid null,
  reviewed_at timestamptz null,
  invited_at timestamptz null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.games (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  sport text not null,
  competition_level text not null,
  league text null,
  level_detail text null,
  game_date date not null,
  start_time time null,
  timezone text null,
  location_address text not null,
  distance_miles numeric null,
  roundtrip_miles numeric null,
  mileage_origin text not null default 'home',
  role text null,
  status text not null,
  game_fee numeric null,
  paid_confirmed boolean not null default false,
  paid_date date null,
  pay_expected numeric null,
  home_team text null,
  away_team text null,
  notes text null,
  platform_confirmations jsonb not null default '{}'::jsonb,
  calendar_event_id uuid null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.calendar_events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  event_type text not null,
  title text not null,
  start_ts timestamptz not null,
  end_ts timestamptz not null,
  all_day boolean not null default false,
  timezone text not null default 'America/New_York',
  location_address text null,
  notes text null,
  source text not null,
  external_ref text null,
  status text not null,
  linked_game_id uuid null,
  platform_confirmations jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.calendar_feeds (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  platform text not null,
  name text not null,
  feed_url text not null,
  enabled boolean not null default true,
  sport text null,
  default_league text null,
  import_start_date date null,
  last_synced_at timestamptz null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.calendar_feed_sync_runs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  feed_id uuid null,
  feed_name text not null,
  platform text not null,
  trigger text not null,
  status text not null,
  started_at timestamptz not null,
  finished_at timestamptz not null,
  duration_ms int not null default 0,
  attempts int not null default 0,
  created_events int not null default 0,
  updated_events int not null default 0,
  created_games int not null default 0,
  updated_games int not null default 0,
  errors jsonb not null default '[]'::jsonb,
  diagnostics jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.calendar_sync_jobs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  feed_id uuid not null,
  feed_name text not null,
  platform text not null,
  trigger text not null,
  status text not null default 'queued' check (status in ('queued','running','succeeded','partial','failed')),
  priority int not null default 10,
  run_after timestamptz not null default now(),
  attempts int not null default 0,
  max_attempts int not null default 3,
  lease_owner text null,
  lease_expires_at timestamptz null,
  started_at timestamptz null,
  finished_at timestamptz null,
  last_error text null,
  result jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'games_calendar_event_fk'
      and conrelid = 'public.games'::regclass
  ) then
    alter table public.games
      add constraint games_calendar_event_fk
      foreign key (calendar_event_id) references public.calendar_events(id)
      on delete set null;
  end if;

  if not exists (
    select 1
    from pg_constraint
    where conname = 'calendar_events_linked_game_fk'
      and conrelid = 'public.calendar_events'::regclass
  ) then
    alter table public.calendar_events
      add constraint calendar_events_linked_game_fk
      foreign key (linked_game_id) references public.games(id)
      on delete set null;
  end if;
end $$;

create table if not exists public.expenses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  expense_date date not null,
  amount numeric not null,
  category text not null,
  vendor text null,
  description text null,
  tax_deductible boolean not null default true,
  game_id uuid null references public.games(id) on delete set null,
  miles numeric null,
  receipt_storage_path text null,
  receipt_file_name text null,
  receipt_mime_type text null,
  receipt_size_bytes bigint null,
  notes text null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.requirement_definitions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  name text not null,
  governing_body text null,
  sport text null,
  competition_level text null,
  frequency text not null,
  required_count int null,
  evidence_type text not null,
  notes text null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.requirement_instances (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  definition_id uuid not null references public.requirement_definitions(id) on delete cascade,
  season_name text null,
  year int null,
  due_date date null,
  status text not null,
  completed_date date null,
  completion_notes text null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.requirement_activities (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  instance_id uuid not null references public.requirement_instances(id) on delete cascade,
  activity_date date not null,
  quantity int not null default 1,
  result text null,
  evidence_link text null,
  evidence_storage_path text null,
  evidence_file_name text null,
  evidence_mime_type text null,
  evidence_size_bytes bigint null,
  notes text null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.csv_imports (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  import_type text not null,
  file_name text not null,
  imported_at timestamptz not null default now(),
  row_count int not null,
  notes text null
);

create table if not exists public.csv_import_rows (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  import_id uuid not null references public.csv_imports(id) on delete cascade,
  row_number int not null,
  raw_json jsonb not null,
  status text not null,
  error_message text null,
  created_calendar_event_id uuid null references public.calendar_events(id) on delete set null,
  created_game_id uuid null references public.games(id) on delete set null
);

create table if not exists public.api_rate_limit_buckets (
  bucket text not null,
  subject_hash text not null,
  window_started_at timestamptz not null default now(),
  request_count integer not null default 0 check (request_count >= 0),
  primary key (bucket, subject_hash),
  check (char_length(bucket) between 1 and 120),
  check (char_length(subject_hash) = 64)
);

-- =========================
-- RLS
-- =========================
alter table public.user_settings enable row level security;
alter table public.user_profiles enable row level security;
alter table public.app_events enable row level security;
alter table public.beta_access_requests enable row level security;
alter table public.games enable row level security;
alter table public.calendar_events enable row level security;
alter table public.calendar_feeds enable row level security;
alter table public.calendar_feed_sync_runs enable row level security;
alter table public.calendar_sync_jobs enable row level security;
alter table public.expenses enable row level security;
alter table public.requirement_definitions enable row level security;
alter table public.requirement_instances enable row level security;
alter table public.requirement_activities enable row level security;
alter table public.csv_imports enable row level security;
alter table public.csv_import_rows enable row level security;
alter table public.api_rate_limit_buckets enable row level security;

do $$
declare
  t text;
begin
  foreach t in array array[
    'user_settings',
    'games','calendar_events','expenses','requirement_definitions',
    'requirement_instances','requirement_activities','csv_imports','csv_import_rows'
  ]
  loop
    execute format('drop policy if exists "select_own_%1$s" on public.%1$s;', t);
    execute format('create policy "select_own_%1$s" on public.%1$s for select to authenticated using ((select auth.uid()) = user_id);', t);

    execute format('drop policy if exists "insert_own_%1$s" on public.%1$s;', t);
    execute format('create policy "insert_own_%1$s" on public.%1$s for insert to authenticated with check ((select auth.uid()) = user_id);', t);

    execute format('drop policy if exists "update_own_%1$s" on public.%1$s;', t);
    execute format('create policy "update_own_%1$s" on public.%1$s for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);', t);

    execute format('drop policy if exists "delete_own_%1$s" on public.%1$s;', t);
    execute format('create policy "delete_own_%1$s" on public.%1$s for delete to authenticated using ((select auth.uid()) = user_id);', t);
  end loop;
end $$;

do $$
declare
  t text;
  policy_name text;
begin
  foreach t in array array['calendar_feeds', 'calendar_feed_sync_runs', 'calendar_sync_jobs', 'beta_access_requests', 'api_rate_limit_buckets']
  loop
    for policy_name in
      select policyname from pg_policies where schemaname = 'public' and tablename = t
    loop
      execute format('drop policy if exists %I on public.%I;', policy_name, t);
    end loop;
  end loop;
end $$;

revoke all privileges on table public.calendar_feeds, public.calendar_feed_sync_runs, public.calendar_sync_jobs, public.beta_access_requests, public.api_rate_limit_buckets from anon, authenticated;

drop policy if exists "select_own_user_profiles" on public.user_profiles;
create policy "select_own_user_profiles"
on public.user_profiles for select to authenticated
using ((select auth.uid()) = user_id);

drop policy if exists "select_own_app_events" on public.app_events;
create policy "select_own_app_events"
on public.app_events for select to authenticated
using ((select auth.uid()) = user_id);

drop policy if exists "delete_own_app_events" on public.app_events;
create policy "delete_own_app_events"
on public.app_events for delete to authenticated
using ((select auth.uid()) = user_id);

create index if not exists idx_games_user_date on public.games(user_id, game_date);
create unique index if not exists idx_user_settings_calendar_export_token on public.user_settings(calendar_export_token) where calendar_export_token is not null;
create index if not exists idx_user_profiles_role on public.user_profiles(role);
create index if not exists idx_user_profiles_subscription_tier on public.user_profiles(subscription_tier);
create index if not exists idx_user_profiles_last_seen on public.user_profiles(last_seen_at desc);
create index if not exists idx_app_events_user_created on public.app_events(user_id, created_at desc);
create index if not exists idx_app_events_type_created on public.app_events(event_type, created_at desc);
create index if not exists idx_beta_access_requests_status_created on public.beta_access_requests(status, created_at desc);
create index if not exists idx_beta_access_requests_created on public.beta_access_requests(created_at desc);
create index if not exists idx_expenses_user_date on public.expenses(user_id, expense_date);
create index if not exists idx_calendar_user_start on public.calendar_events(user_id, start_ts);
create unique index if not exists idx_calendar_events_user_external_ref on public.calendar_events(user_id, external_ref) where external_ref is not null;
create index if not exists idx_calendar_feeds_user_platform on public.calendar_feeds(user_id, platform);
create index if not exists idx_calendar_feed_sync_runs_user_started on public.calendar_feed_sync_runs(user_id, started_at desc);
create index if not exists idx_calendar_feed_sync_runs_feed_started on public.calendar_feed_sync_runs(feed_id, started_at desc);
create index if not exists idx_calendar_sync_jobs_due on public.calendar_sync_jobs(status, run_after, priority desc);
create index if not exists idx_calendar_sync_jobs_user_created on public.calendar_sync_jobs(user_id, created_at desc);
create index if not exists idx_calendar_sync_jobs_feed_status on public.calendar_sync_jobs(feed_id, status);
create unique index if not exists idx_calendar_sync_jobs_one_active_per_feed
on public.calendar_sync_jobs(feed_id)
where status in ('queued','running');
create index if not exists idx_api_rate_limit_buckets_expiry on public.api_rate_limit_buckets(window_started_at);

create or replace function public.consume_api_rate_limit(
  p_bucket text,
  p_subject_hash text,
  p_limit integer,
  p_window_seconds integer
)
returns table(allowed boolean, retry_after_seconds integer)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_now timestamptz := clock_timestamp();
  v_window_started_at timestamptz;
  v_request_count integer;
begin
  if char_length(coalesce(p_bucket, '')) not between 1 and 120
    or char_length(coalesce(p_subject_hash, '')) <> 64
    or p_limit < 1
    or p_limit > 100000
    or p_window_seconds < 1
    or p_window_seconds > 86400 then
    raise exception 'invalid rate limit parameters';
  end if;

  insert into public.api_rate_limit_buckets(bucket, subject_hash, window_started_at, request_count)
  values (p_bucket, p_subject_hash, v_now, 1)
  on conflict (bucket, subject_hash) do update
  set window_started_at = case
        when public.api_rate_limit_buckets.window_started_at <= v_now - make_interval(secs => p_window_seconds) then v_now
        else public.api_rate_limit_buckets.window_started_at
      end,
      request_count = case
        when public.api_rate_limit_buckets.window_started_at <= v_now - make_interval(secs => p_window_seconds) then 1
        else public.api_rate_limit_buckets.request_count + 1
      end
  returning window_started_at, request_count into v_window_started_at, v_request_count;

  allowed := v_request_count <= p_limit;
  retry_after_seconds := case
    when allowed then 0
    else greatest(1, ceil(extract(epoch from (v_window_started_at + make_interval(secs => p_window_seconds) - v_now)))::integer)
  end;
  return next;
end;
$$;

revoke all on function public.consume_api_rate_limit(text, text, integer, integer) from public, anon, authenticated;
grant execute on function public.consume_api_rate_limit(text, text, integer, integer) to service_role;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'requirement-evidence',
  'requirement-evidence',
  false,
  10485760,
  array['application/pdf','image/jpeg','image/png','image/webp']
)
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'expense-receipts',
  'expense-receipts',
  false,
  10485760,
  array['application/pdf','image/jpeg','image/png','image/webp']
)
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "requirement_evidence_select_own" on storage.objects;
create policy "requirement_evidence_select_own"
on storage.objects for select to authenticated
using (
  bucket_id = 'requirement-evidence'
  and auth.uid()::text = (storage.foldername(name))[1]
);

drop policy if exists "requirement_evidence_insert_own" on storage.objects;
create policy "requirement_evidence_insert_own"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'requirement-evidence'
  and auth.uid()::text = (storage.foldername(name))[1]
);

drop policy if exists "requirement_evidence_update_own" on storage.objects;
create policy "requirement_evidence_update_own"
on storage.objects for update to authenticated
using (
  bucket_id = 'requirement-evidence'
  and auth.uid()::text = (storage.foldername(name))[1]
)
with check (
  bucket_id = 'requirement-evidence'
  and auth.uid()::text = (storage.foldername(name))[1]
);

drop policy if exists "requirement_evidence_delete_own" on storage.objects;
create policy "requirement_evidence_delete_own"
on storage.objects for delete to authenticated
using (
  bucket_id = 'requirement-evidence'
  and auth.uid()::text = (storage.foldername(name))[1]
);

drop policy if exists "expense_receipts_select_own" on storage.objects;
create policy "expense_receipts_select_own"
on storage.objects for select to authenticated
using (
  bucket_id = 'expense-receipts'
  and auth.uid()::text = (storage.foldername(name))[1]
);

drop policy if exists "expense_receipts_insert_own" on storage.objects;
create policy "expense_receipts_insert_own"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'expense-receipts'
  and auth.uid()::text = (storage.foldername(name))[1]
);

drop policy if exists "expense_receipts_update_own" on storage.objects;
create policy "expense_receipts_update_own"
on storage.objects for update to authenticated
using (
  bucket_id = 'expense-receipts'
  and auth.uid()::text = (storage.foldername(name))[1]
)
with check (
  bucket_id = 'expense-receipts'
  and auth.uid()::text = (storage.foldername(name))[1]
);

drop policy if exists "expense_receipts_delete_own" on storage.objects;
create policy "expense_receipts_delete_own"
on storage.objects for delete to authenticated
using (
  bucket_id = 'expense-receipts'
  and auth.uid()::text = (storage.foldername(name))[1]
);
