-- ROB RUN DATABASE — fondations commerciales (préparation uniquement)
-- Aucun prestataire de paiement n'est connecté et aucun paiement n'est activé.
-- Les prix sont des propositions de travail et restent non publiés.

begin;
create table if not exists public.plans (
 id uuid primary key default gen_random_uuid(),
 code text not null unique,
 name text not null,
 description text,
 billing_interval text not null default 'month' check (billing_interval in ('month','year','lifetime')),
 price_minor integer not null default 0 check (price_minor >= 0),
 currency char(3) not null default 'EUR',
 is_published boolean not null default false,
 checkout_enabled boolean not null default false,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create table if not exists public.features (
 id uuid primary key default gen_random_uuid(),
 code text not null unique,
 name text not null,
 description text,
 created_at timestamptz not null default now()
);
create table if not exists public.plan_features (
 plan_id uuid not null references public.plans(id) on delete cascade,
 feature_id uuid not null references public.features(id) on delete cascade,
 enabled boolean not null default true,
 limit_value integer,
 primary key(plan_id,feature_id)
);
create table if not exists public.subscriptions (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 plan_id uuid not null references public.plans(id),
 status text not null default 'pending' check(status in ('pending','trialing','active','past_due','canceled','expired','incomplete')),
 provider text,
 provider_customer_id text,
 provider_subscription_id text unique,
 current_period_start timestamptz,
 current_period_end timestamptz,
 cancel_at_period_end boolean not null default false,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create table if not exists public.payments (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 subscription_id uuid references public.subscriptions(id) on delete set null,
 provider text,
 provider_payment_id text unique,
 amount_minor integer not null check(amount_minor >= 0),
 currency char(3) not null default 'EUR',
 status text not null default 'pending' check(status in ('pending','succeeded','failed','refunded','partially_refunded')),
 paid_at timestamptz,
 created_at timestamptz not null default now()
);
create table if not exists public.user_entitlements (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 feature_id uuid not null references public.features(id) on delete cascade,
 source_subscription_id uuid references public.subscriptions(id) on delete set null,
 enabled boolean not null default true,
 valid_from timestamptz not null default now(),
 valid_until timestamptz,
 created_at timestamptz not null default now()
);
create index if not exists subscriptions_user_id_idx on public.subscriptions(user_id);
create index if not exists payments_user_id_idx on public.payments(user_id);
create index if not exists entitlements_user_id_idx on public.user_entitlements(user_id);

alter table public.plans enable row level security;
alter table public.features enable row level security;
alter table public.plan_features enable row level security;
alter table public.subscriptions enable row level security;
alter table public.payments enable row level security;
alter table public.user_entitlements enable row level security;

drop policy if exists "Published plans are readable" on public.plans;
create policy "Published plans are readable" on public.plans for select to anon,authenticated using(is_published=true);
drop policy if exists "Features for published plans are readable" on public.features;
create policy "Features for published plans are readable" on public.features for select to anon,authenticated using(
 exists(select 1 from public.plan_features pf join public.plans p on p.id=pf.plan_id where pf.feature_id=features.id and p.is_published=true)
);
drop policy if exists "Published plan features are readable" on public.plan_features;
create policy "Published plan features are readable" on public.plan_features for select to anon,authenticated using(
 exists(select 1 from public.plans p where p.id=plan_features.plan_id and p.is_published=true)
);
drop policy if exists "Users can read their own subscriptions" on public.subscriptions;
create policy "Users can read their own subscriptions" on public.subscriptions for select to authenticated using(auth.uid()=user_id);
drop policy if exists "Users can read their own payments" on public.payments;
create policy "Users can read their own payments" on public.payments for select to authenticated using(auth.uid()=user_id);
drop policy if exists "Users can read their own entitlements" on public.user_entitlements;
create policy "Users can read their own entitlements" on public.user_entitlements for select to authenticated using(auth.uid()=user_id);

revoke all on public.plans,public.features,public.plan_features,public.subscriptions,public.payments,public.user_entitlements from anon,authenticated;
grant select on public.plans,public.features,public.plan_features to anon,authenticated;
grant select on public.subscriptions,public.payments,public.user_entitlements to authenticated;
-- Les écritures seront effectuées uniquement par un backend de confiance / Edge Function.
commit;
