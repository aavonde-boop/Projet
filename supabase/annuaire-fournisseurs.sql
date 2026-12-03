-- ════════════════════════════════════════════════════════════════════
--  Gestion des services · Annuaire des fournisseurs (identifiants et mots de passe)
--  Réservé à Arnaud AVONDE et Julia POITIER (administrateurs).
--  À coller une seule fois dans Supabase › SQL Editor › Run.
--  Aucune donnée ici : le fichier Excel s'importe depuis l'application.
-- ════════════════════════════════════════════════════════════════════

create table if not exists public.annuaire_fournisseurs (
  id          bigint generated always as identity primary key,
  type_achat  text,
  nom         text not null,
  tel         text,
  email       text,
  site        text,
  identifiant text,
  mdp         text,
  contrat     text,
  machine     text,
  delai       text,
  notes       text,
  maj         timestamptz not null default now(),
  maj_par     text
);

-- Qui y a accès : administrateur ET (Arnaud ou Julia)
create or replace function public.gs_annuaire_ok() returns boolean
language sql stable security definer set search_path = public as $$
  select public.gs_est_admin()
     and (public.gs_email() like '%avonde%' or public.gs_email() like '%poitier%')
$$;

alter table public.annuaire_fournisseurs enable row level security;

-- Personne d'autre (ni les assistantes, ni le public) ne peut lire ou écrire
revoke all on public.annuaire_fournisseurs from anon;
grant select, insert, update, delete on public.annuaire_fournisseurs to authenticated;

drop policy if exists annuaire_lecture  on public.annuaire_fournisseurs;
drop policy if exists annuaire_ajout    on public.annuaire_fournisseurs;
drop policy if exists annuaire_modif    on public.annuaire_fournisseurs;
drop policy if exists annuaire_suppr    on public.annuaire_fournisseurs;

create policy annuaire_lecture on public.annuaire_fournisseurs for select to authenticated using (public.gs_annuaire_ok());
create policy annuaire_ajout   on public.annuaire_fournisseurs for insert to authenticated with check (public.gs_annuaire_ok());
create policy annuaire_modif   on public.annuaire_fournisseurs for update to authenticated using (public.gs_annuaire_ok()) with check (public.gs_annuaire_ok());
create policy annuaire_suppr   on public.annuaire_fournisseurs for delete to authenticated using (public.gs_annuaire_ok());

-- Vérification : doit afficher « rowsecurity = true »
select relname, relrowsecurity as rowsecurity from pg_class where relname = 'annuaire_fournisseurs';
