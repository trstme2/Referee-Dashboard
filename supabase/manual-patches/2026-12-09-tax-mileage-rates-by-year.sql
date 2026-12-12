-- Run before deploying the Tax page change. Do not backfill legacy flat rates:
-- they were not saved with a year and may be only an old schema default.
alter table public.user_settings
  add column if not exists tax_mileage_rates_by_year jsonb not null default '{}'::jsonb;
