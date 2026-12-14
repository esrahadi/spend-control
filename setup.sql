-- Spend Control — database setup for Supabase
-- Paste this whole file into Supabase → SQL Editor → New query, then press Run.
-- It is safe to run more than once.

-- 1. One table holds all of your data. Every row belongs to one signed-in user.
create table if not exists public.docs (
  user_id    uuid        not null default auth.uid() references auth.users(id) on delete cascade,
  path       text        not null,
  data       jsonb       not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (user_id, path)
);
create index if not exists docs_user_updated on public.docs (user_id, updated_at);

-- 2. Row Level Security: each user can only ever see and change their own rows.
alter table public.docs enable row level security;
drop policy if exists "own rows only" on public.docs;
create policy "own rows only" on public.docs
  for all to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- 3. Deep merge used for partial updates (objects merge, everything else is replaced).
create or replace function public.jsonb_deep_merge(a jsonb, b jsonb)
returns jsonb language sql immutable as $$
  select case
    when jsonb_typeof(a) = 'object' and jsonb_typeof(b) = 'object' then (
      select coalesce(jsonb_object_agg(k,
        case
          when a ? k and b ? k then public.jsonb_deep_merge(a -> k, b -> k)
          when b ? k then b -> k
          else a -> k
        end), '{}'::jsonb)
      from (select jsonb_object_keys(a) as k union select jsonb_object_keys(b)) keys
    )
    else b
  end
$$;

-- 4. Write helpers (run as the signed-in user, so the security rules above still apply).
create or replace function public.set_doc(p_path text, p_data jsonb)
returns void language plpgsql security invoker set search_path = public as $$
begin
  if auth.uid() is null then raise exception 'not signed in'; end if;
  insert into public.docs (user_id, path, data, updated_at)
  values (auth.uid(), p_path, p_data, now())
  on conflict (user_id, path) do update set data = excluded.data, updated_at = now();
end $$;

create or replace function public.merge_doc(p_path text, p_data jsonb)
returns void language plpgsql security invoker set search_path = public as $$
begin
  if auth.uid() is null then raise exception 'not signed in'; end if;
  insert into public.docs (user_id, path, data, updated_at)
  values (auth.uid(), p_path, p_data, now())
  on conflict (user_id, path) do update
    set data = public.jsonb_deep_merge(public.docs.data, excluded.data), updated_at = now();
end $$;

revoke all on function public.set_doc(text, jsonb) from public, anon;
revoke all on function public.merge_doc(text, jsonb) from public, anon;
grant execute on function public.set_doc(text, jsonb) to authenticated;
grant execute on function public.merge_doc(text, jsonb) to authenticated;
grant select, insert, update, delete on public.docs to authenticated;

-- 5. Live updates between your phone and laptop.
do $$
begin
  if not exists (select 1 from pg_publication_tables
                 where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'docs') then
    alter publication supabase_realtime add table public.docs;
  end if;
end $$;
