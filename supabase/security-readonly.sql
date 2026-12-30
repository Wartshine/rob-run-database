-- ROB RUN DATABASE — permissions de sécurité
-- Objectif : autoriser la lecture publique, mais aucune écriture depuis le navigateur.
-- La clé service_role utilisée uniquement par GitHub Actions n'est pas modifiée.

begin;

-- Autoriser l'accès au schéma public pour les rôles de l'application.
grant usage on schema public to anon, authenticated;

-- Les visiteurs peuvent lire les données, mais pas les modifier.
grant select on table
  public.items,
  public.locations,
  public.loot_rates,
  public.patches
to anon, authenticated;

revoke insert, update, delete, truncate, references, trigger
on table
  public.items,
  public.locations,
  public.loot_rates,
  public.patches
from anon, authenticated;

commit;
