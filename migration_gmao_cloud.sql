-- GMAO CLM : espace de données centralisé (additif, n'altère aucune table existante)
-- DÉJÀ APPLIQUÉ sur le projet jtqhtmtxdthkxtneaujk le 2026-12-16 (conservé ici pour référence et reconstruction).
-- Accès réservé aux membres actifs du service S19 (règle existante private.is_maintenance_member()).

-- 1) Document d'exploitation partagé (une seule ligne, versionnée)
create table if not exists public.gmao_state (
  id int primary key default 1 check (id = 1),
  version bigint not null default 0,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  updated_by uuid references auth.users(id) on delete set null
);
insert into public.gmao_state (id) values (1) on conflict (id) do nothing;
alter table public.gmao_state enable row level security;
revoke all on public.gmao_state from anon, authenticated;
grant select on public.gmao_state to authenticated;
grant update (data) on public.gmao_state to authenticated;

create policy "gmao_state_members_select" on public.gmao_state
  for select to authenticated using ((select private.is_maintenance_member()));
create policy "gmao_state_members_update" on public.gmao_state
  for update to authenticated
  using ((select private.is_maintenance_member()))
  with check ((select private.is_maintenance_member()));

-- verrouillage optimiste : chaque écriture incrémente la version (le client écrit avec « where version = N »)
create or replace function public.gmao_state_bump() returns trigger
language plpgsql security invoker set search_path = public as $$
begin
  if jsonb_typeof(new.data) <> 'object' then raise exception 'gmao_state.data doit être un objet JSON'; end if;
  if pg_column_size(new.data) > 8000000 then raise exception 'gmao_state.data trop volumineux'; end if;
  new.version := old.version + 1;
  new.updated_at := now();
  new.updated_by := auth.uid();
  return new;
end $$;
create trigger gmao_state_bump before update on public.gmao_state
  for each row execute function public.gmao_state_bump();

-- 2) Photos des interventions (stockées une fois, identifiées par leur empreinte)
create table if not exists public.gmao_photos (
  id text primary key check (id ~ '^[0-9a-f]{16,64}$'),
  data text not null check (data like 'data:image/%' and length(data) <= 700000),
  created_by uuid default auth.uid() references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);
alter table public.gmao_photos enable row level security;
revoke all on public.gmao_photos from anon, authenticated;
grant select, insert on public.gmao_photos to authenticated;
create policy "gmao_photos_members_select" on public.gmao_photos
  for select to authenticated using ((select private.is_maintenance_member()));
create policy "gmao_photos_members_insert" on public.gmao_photos
  for insert to authenticated with check ((select private.is_maintenance_member()));

-- 3) Photos des signalements du personnel (dépôt anonyme autorisé, lecture réservée à la maintenance)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('signalements', 'signalements', false, 700000, array['image/jpeg'])
on conflict (id) do nothing;

create policy "gmao_signalements_photo_insert" on storage.objects
  for insert to anon, authenticated
  with check (bucket_id = 'signalements' and name ~ '^SG-[0-9]{8}-[A-F0-9]{6}/photo\.jpg$');
create policy "gmao_signalements_photo_select" on storage.objects
  for select to authenticated
  using (bucket_id = 'signalements' and (select private.is_maintenance_member()));

-- 4) Fin du changement de mot de passe obligatoire (le profil n'est pas modifiable directement)
create or replace function public.gmao_password_changed() returns boolean
language plpgsql security definer set search_path = public as $$
declare ok boolean;
begin
  update public.profils p set doit_changer_mot_de_passe = false
   where p.id = auth.uid() and p.actif = true
     and exists (select 1 from auth.users u where u.id = p.id and u.updated_at > now() - interval '15 minutes')
  returning true into ok;
  return coalesce(ok, false);
end $$;
revoke all on function public.gmao_password_changed() from public, anon;
grant execute on function public.gmao_password_changed() to authenticated;
