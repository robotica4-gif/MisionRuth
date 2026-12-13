-- Ejecutar una sola vez en Supabase > SQL Editor.
-- Guarda el avance de Ruth por navegador sin pedirle crear una cuenta.
create table if not exists public.mision_progress (
  progress_key uuid primary key,
  progress jsonb not null default '{"gamesWon":[],"questionsWon":[]}'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.mision_progress enable row level security;
revoke all on public.mision_progress from anon, authenticated;

create or replace function public.get_mision_progress(p_key uuid)
returns jsonb language sql security definer set search_path = public as $$
  select coalesce(
    (select jsonb_build_object('progress', progress)
     from public.mision_progress where progress_key = p_key),
    jsonb_build_object('progress', jsonb_build_object('gamesWon','[]'::jsonb,'questionsWon','[]'::jsonb))
  );
$$;

create or replace function public.save_mision_progress(p_key uuid, p_progress jsonb)
returns boolean language plpgsql security definer set search_path = public as $$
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
