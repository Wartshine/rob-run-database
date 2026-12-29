-- ROB RUN DATABASE : schéma initial Supabase
create extension if not exists pgcrypto;
create table if not exists public.items (
 id uuid primary key default gen_random_uuid(), name text not null, category text, rarity text,
 value text, description text, image_url text, source_url text, confidence text default 'unverified',
 created_at timestamptz default now(), updated_at timestamptz default now()
);
create table if not exists public.locations (
 id uuid primary key default gen_random_uuid(), name text not null, area text, building text,
 floor text, container_type text, x numeric, y numeric, notes text, source_url text,
 confidence text default 'unverified', created_at timestamptz default now()
);
create table if not exists public.loot_rates (
 id uuid primary key default gen_random_uuid(), item_name text not null, chance_percent numeric,
 context text, sample_size integer, confidence text default 'unknown', source_url text,
 notes text, verified_at timestamptz, created_at timestamptz default now(),
 constraint loot_rate_range check(chance_percent is null or (chance_percent>=0 and chance_percent<=100))
);
create table if not exists public.patches (
 id text primary key, title text not null, published_at timestamptz, contents text,
 source_url text, author text, created_at timestamptz default now()
);
alter table public.items enable row level security;
alter table public.locations enable row level security;
alter table public.loot_rates enable row level security;
alter table public.patches enable row level security;
-- Lecture publique seulement. Les écritures automatiques passent par la clé service_role côté GitHub Actions.
create policy "public read items" on public.items for select using (true);
create policy "public read locations" on public.locations for select using (true);
create policy "public read loot rates" on public.loot_rates for select using (true);
create policy "public read patches" on public.patches for select using (true);
