create extension if not exists pgcrypto;
create table if not exists public.admins(user_id uuid primary key references auth.users(id) on delete cascade);
create table if not exists public.mision_config(id int primary key default 1 check(id=1),config jsonb not null default '{}'::jsonb,updated_at timestamptz not null default now());
insert into public.mision_config(id,config) values(1,'{}') on conflict(id) do nothing;
create or replace function public.is_mision_unlocked() returns boolean language sql stable security definer set search_path=public as $$ select now() >= timestamptz '2026-12-14 00:00:00 America/Lima' $$;
create or replace function public.is_mision_admin() returns boolean language sql stable security definer set search_path=public as $$ select exists(select 1 from public.admins where user_id=auth.uid()) $$;
create or replace function public.get_mision_config() returns jsonb language plpgsql stable security definer set search_path=public as $$ begin if not public.is_mision_unlocked() then return jsonb_build_object('unlocked',false); end if; return jsonb_build_object('unlocked',true,'config',(select config from public.mision_config where id=1)); end $$;
alter table public.admins enable row level security; alter table public.mision_config enable row level security;
create policy "admin config select" on public.mision_config for select to authenticated using(public.is_mision_admin());
create policy "admin config update" on public.mision_config for all to authenticated using(public.is_mision_admin()) with check(public.is_mision_admin());
drop policy if exists "admin upload mission assets" on storage.objects;
create policy "admin upload mission assets" on storage.objects for insert to authenticated with check(bucket_id='mision-assets' and public.is_mision_admin());
drop policy if exists "admin manage mission assets" on storage.objects;
create policy "admin manage mission assets" on storage.objects for all to authenticated using(bucket_id='mision-assets' and public.is_mision_admin()) with check(bucket_id='mision-assets' and public.is_mision_admin());
drop policy if exists "read mission assets after launch" on storage.objects;
create policy "read mission assets after launch" on storage.objects for select to anon,authenticated using(bucket_id='mision-assets' and public.is_mision_unlocked());
grant execute on function public.get_mision_config() to anon,authenticated; grant execute on function public.is_mision_unlocked() to anon,authenticated;

-- Progreso anónimo por navegador: conserva las etapas completadas aunque Ruth cierre la página.
create table if not exists public.mision_progress (
  progress_key uuid primary key,
  progress jsonb not null default '{"gamesWon":[],"questionsWon":[]}'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.mision_progress enable row level security;
revoke all on public.mision_progress from anon, authenticated;

create or replace function public.get_mision_progress(p_key uuid)
returns jsonb
language sql
security definer
set search_path = public
as $$
  select coalesce(
    (select jsonb_build_object('progress', progress)
     from public.mision_progress where progress_key = p_key),
    jsonb_build_object('progress', jsonb_build_object('gamesWon','[]'::jsonb,'questionsWon','[]'::jsonb))
  );
$$;

create or replace function public.save_mision_progress(p_key uuid, p_progress jsonb)
returns boolean
language plpgsql
security definer
set search_path = public
as $$
begin
  if jsonb_typeof(p_progress) <> 'object'
     or jsonb_typeof(p_progress->'gamesWon') <> 'array'
     or jsonb_typeof(p_progress->'questionsWon') <> 'array' then
    raise exception 'Formato de progreso no válido';
  end if;
  insert into public.mision_progress(progress_key, progress, updated_at)
  values (p_key, p_progress, now())
  on conflict (progress_key) do update
    set progress = excluded.progress, updated_at = now();
  return true;
end;
$$;

grant execute on function public.get_mision_progress(uuid) to anon, authenticated;
grant execute on function public.save_mision_progress(uuid, jsonb) to anon, authenticated;
