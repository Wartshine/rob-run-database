-- ROB RUN DATABASE — contrôle centralisé des fonctionnalités
-- Fondation de sécurité uniquement : aucun paiement ni abonnement n'est activé.
-- Cette fonction vérifie les droits dans PostgreSQL, à partir de auth.uid().
-- Elle ne remplace pas l'ajout de contrôles RLS sur les tables/fonctions qui exposeront
-- ultérieurement des fonctionnalités payantes.

begin;

create or replace function public.has_feature(p_feature_code text)
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public
as $$
  select
    auth.uid() is not null
    and (
      -- Droit accordé explicitement par le backend (ex. accès offert ou exception).
      exists (
        select 1
        from public.user_entitlements ue
        join public.features f on f.id = ue.feature_id
        where ue.user_id = auth.uid()
          and f.code = p_feature_code
          and ue.enabled = true
          and ue.valid_from <= now()
          and (ue.valid_until is null or ue.valid_until > now())
      )

      -- Fonctionnalités incluses dans l'offre gratuite : toujours conservées.
      or exists (
        select 1
        from public.plan_features pf
        join public.features f on f.id = pf.feature_id
        join public.plans p on p.id = pf.plan_id
        where f.code = p_feature_code
          and p.code = 'free'
          and pf.enabled = true
      )

      -- Fonctionnalités du ou des abonnements actifs/trialing de l'utilisateur.
      or exists (
        select 1
        from public.subscriptions s
        join public.plan_features pf on pf.plan_id = s.plan_id
        join public.features f on f.id = pf.feature_id
        where s.user_id = auth.uid()
          and s.status in ('active', 'trialing')
          and (s.current_period_start is null or s.current_period_start <= now())
          and (s.current_period_end is null or s.current_period_end > now())
          and f.code = p_feature_code
          and pf.enabled = true
      )
    );
$$;

-- Empêche les visiteurs anonymes d'appeler cette fonction.
revoke all on function public.has_feature(text) from public;
revoke all on function public.has_feature(text) from anon;
grant execute on function public.has_feature(text) to authenticated;

comment on function public.has_feature(text) is
'Vérifie côté PostgreSQL si l''utilisateur connecté possède une fonctionnalité. À utiliser dans les futures politiques RLS et fonctions serveur.';

commit;
