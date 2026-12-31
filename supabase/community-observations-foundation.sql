-- ROB RUN DATABASE — fondation de collecte communautaire
-- PREPARATION UNIQUEMENT : ce fichier n'a pas été exécuté sur Supabase.
-- Les observations restent en attente de validation ; elles ne deviennent jamais
-- automatiquement des probabilités ou des données vérifiées.
begin;

create table if not exists public.community_observations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete set null,
  client_event_id uuid not null,
  observation_type text not null check (
    observation_type in ('item_found','location_seen','container_looted','run_summary')
  ),
  item_id bigint references public.items(id) on delete set null,
  location_id bigint references public.locations(id) on delete set null,
  quantity integer check (quantity is null or quantity > 0),
  observed_at timestamptz not null default now(),
  game_version text,
  patch_version text,
  evidence_url text,
  details jsonb not null default '{}'::jsonb
    check (jsonb_typeof(details) = 'object'),
  review_status text not null default 'pending'
    check (review_status in ('pending','community','verified','rejected')),
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  unique(user_id, client_event_id),
  check (item_id is not null or location_id is not null or observation_type = 'run_summary')
);

create index if not exists community_observations_status_created_idx
  on public.community_observations(review_status, created_at desc);
create index if not exists community_observations_item_idx
  on public.community_observations(item_id) where item_id is not null;
create index if not exists community_observations_location_idx
  on public.community_observations(location_id) where location_id is not null;
create index if not exists community_observations_user_idx
  on public.community_observations(user_id, created_at desc);

alter table public.community_observations enable row level security;

drop policy if exists "Users can submit pending observations" on public.community_observations;
create policy "Users can submit pending observations"
  on public.community_observations
  for insert to authenticated
  with check (auth.uid() = user_id and review_status = 'pending');

drop policy if exists "Users can read their own observations" on public.community_observations;
create policy "Users can read their own observations"
  on public.community_observations
  for select to authenticated
  using (auth.uid() = user_id);

revoke all on public.community_observations from anon, authenticated;
grant select, insert on public.community_observations to authenticated;

comment on table public.community_observations is
'Observations communautaires brutes. Validation serveur requise avant toute utilisation dans les statistiques publiques.';

commit;
