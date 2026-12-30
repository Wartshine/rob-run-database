-- ROB RUN DATABASE: corriger la contrainte utilisée par l'upsert Steam.
-- À exécuter dans Supabase > SQL Editor.
begin;

-- Si des annonces ont déjà été importées plusieurs fois, conserver une seule ligne par id.
with duplicates as (
  select ctid,
         row_number() over (partition by id order by ctid desc) as row_num
  from public.patches
  where id is not null
)
delete from public.patches as p
using duplicates as d
where p.ctid = d.ctid
  and d.row_num > 1;

-- Permet à PostgREST/Supabase d'utiliser on_conflict="id".
create unique index if not exists patches_id_unique_idx
  on public.patches (id);

commit;
