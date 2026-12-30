-- ROB RUN DATABASE — catalogue initial des offres et fonctionnalités
-- Préparation uniquement : aucune offre n'est publiée et aucun paiement n'est activé.
-- Les fonctionnalités listées constituent une feuille de route ; elles ne sont pas toutes implémentées dans l'application.

begin;

insert into public.plans
  (code, name, description, billing_interval, price_minor, currency, is_published, checkout_enabled)
values
  ('free', 'Gratuit', 'Accès aux informations essentielles de ROB RUN DATABASE.', 'month', 0, 'EUR', false, false),
  ('explorer', 'Explorer', 'Outils supplémentaires de recherche, de personnalisation et de préparation.', 'month', 399, 'EUR', false, false),
  ('pro', 'Pro', 'Outils avancés d’analyse du loot et de comparaison des runs.', 'month', 599, 'EUR', false, false),
  ('vip', 'VIP', 'Outils avancés de planification, d’optimisation et d’exploitation des données.', 'month', 999, 'EUR', false, false)
on conflict (code) do update set
  name = excluded.name,
  description = excluded.description,
  billing_interval = excluded.billing_interval,
  price_minor = excluded.price_minor,
  currency = excluded.currency,
  is_published = false,
  checkout_enabled = false,
  updated_at = now();

insert into public.features (code, name, description)
values
  ('map_basic', 'Carte interactive', 'Consulter la carte et les lieux documentés.'),
  ('item_catalog', 'Catalogue des objets et lieux', 'Consulter les objets et les lieux documentés, leurs catégories et leurs informations disponibles.'),
  ('loot_transparency', 'Transparence des données de loot', 'Consulter les observations, leurs sources, leurs échantillons et leurs niveaux de confiance.'),
  ('patch_history', 'Historique des mises à jour', 'Consulter les annonces et changements documentés.'),
  ('basic_search', 'Recherche de base', 'Rechercher des objets et des lieux.'),
  ('advanced_map_filters', 'Filtres avancés de carte', 'Filtrer les lieux et points d’intérêt selon plusieurs critères.'),
  ('favorites', 'Favoris', 'Enregistrer des objets et lieux favoris.'),
  ('saved_routes', 'Itinéraires enregistrés', 'Enregistrer et retrouver ses itinéraires.'),
  ('advanced_search', 'Recherche avancée', 'Combiner plusieurs critères de recherche.'),
  ('loot_analytics', 'Analyses statistiques du loot', 'Explorer les statistiques calculées à partir des observations disponibles, avec leurs limites et leurs échantillons.'),
  ('run_comparison', 'Comparaison des runs', 'Comparer des runs lorsque les données disponibles sont suffisantes.'),
  ('route_planner', 'Planificateur de runs', 'Construire des itinéraires à partir des lieux et données documentés.'),
  ('multi_route_optimization', 'Optimisation multi-itinéraires', 'Comparer plusieurs itinéraires selon des critères configurables lorsque les données le permettent.'),
  ('personal_dashboard', 'Tableau de bord personnalisé', 'Regrouper ses favoris, itinéraires et analyses.'),
  ('data_export', 'Export de données', 'Exporter certaines données et analyses dans des formats pris en charge.')
on conflict (code) do update set
  name = excluded.name,
  description = excluded.description;

-- Chaque formule reçoit les fonctionnalités de son niveau et des niveaux précédents.
with mapping(plan_code, feature_code, enabled, limit_value) as (
  values
    ('free', 'map_basic', true, null::integer),
    ('free', 'item_catalog', true, null::integer),
    ('free', 'loot_transparency', true, null::integer),
    ('free', 'patch_history', true, null::integer),
    ('free', 'basic_search', true, null::integer),

    ('explorer', 'map_basic', true, null::integer),
    ('explorer', 'item_catalog', true, null::integer),
    ('explorer', 'loot_transparency', true, null::integer),
    ('explorer', 'patch_history', true, null::integer),
    ('explorer', 'basic_search', true, null::integer),
    ('explorer', 'advanced_map_filters', true, null::integer),
    ('explorer', 'favorites', true, null::integer),
    ('explorer', 'saved_routes', true, null::integer),
    ('explorer', 'advanced_search', true, null::integer),

    ('pro', 'map_basic', true, null::integer),
    ('pro', 'item_catalog', true, null::integer),
    ('pro', 'loot_transparency', true, null::integer),
    ('pro', 'patch_history', true, null::integer),
    ('pro', 'basic_search', true, null::integer),
    ('pro', 'advanced_map_filters', true, null::integer),
    ('pro', 'favorites', true, null::integer),
    ('pro', 'saved_routes', true, null::integer),
    ('pro', 'advanced_search', true, null::integer),
    ('pro', 'loot_analytics', true, null::integer),
    ('pro', 'run_comparison', true, null::integer),
    ('pro', 'route_planner', true, null::integer),

    ('vip', 'map_basic', true, null::integer),
    ('vip', 'item_catalog', true, null::integer),
    ('vip', 'loot_transparency', true, null::integer),
    ('vip', 'patch_history', true, null::integer),
    ('vip', 'basic_search', true, null::integer),
    ('vip', 'advanced_map_filters', true, null::integer),
    ('vip', 'favorites', true, null::integer),
    ('vip', 'saved_routes', true, null::integer),
    ('vip', 'advanced_search', true, null::integer),
    ('vip', 'loot_analytics', true, null::integer),
    ('vip', 'run_comparison', true, null::integer),
    ('vip', 'route_planner', true, null::integer),
    ('vip', 'multi_route_optimization', true, null::integer),
    ('vip', 'personal_dashboard', true, null::integer),
    ('vip', 'data_export', true, null::integer)
)
insert into public.plan_features (plan_id, feature_id, enabled, limit_value)
select p.id, f.id, m.enabled, m.limit_value
from mapping m
join public.plans p on p.code = m.plan_code
join public.features f on f.code = m.feature_code
on conflict (plan_id, feature_id) do update set
  enabled = excluded.enabled,
  limit_value = excluded.limit_value;

commit;
