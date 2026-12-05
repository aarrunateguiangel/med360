-- MED360: ejecutar una vez en SQL Editor de un proyecto Supabase propio.
-- El cliente usa únicamente la clave pública publishable/anon.
create table if not exists public.med_admins (user_id uuid primary key references auth.users(id) on delete cascade);
create table if not exists public.med_posts (
  id bigint generated always as identity primary key,
  author uuid not null references auth.users(id) on delete cascade,
  name text not null default 'Estudiante',
  kind text not null check (kind in ('chat','forum','reply')),
  category text not null check (category in ('Anatomía humana','Fisiología humana','Histología y embriología','Casos clínicos educativos','Preparación para exámenes','Investigación científica','Recursos académicos')),
  parent bigint references public.med_posts(id) on delete cascade,
  title text not null default '' check (char_length(title)<=180),
  body text not null check (char_length(btrim(body)) between 1 and 3000),
  created timestamptz not null default now(),
  hidden boolean not null default false,
  check ((kind='reply' and parent is not null) or (kind in ('chat','forum') and parent is null)),
  check (kind <> 'forum' or char_length(btrim(title))>0)
);
create table if not exists public.med_reports (
  id bigint generated always as identity primary key,
  reporter uuid not null references auth.users(id) on delete cascade,
  post_id bigint not null references public.med_posts(id) on delete cascade,
  reason text not null check (char_length(btrim(reason)) between 1 and 300),
  created timestamptz not null default now(),
  unique(reporter,post_id)
);
create or replace function public.med_is_admin() returns boolean language sql stable security definer set search_path='' as $$select exists(select 1 from public.med_admins where user_id=auth.uid())$$;
revoke all on function public.med_is_admin() from public;
grant execute on function public.med_is_admin() to authenticated;
create or replace function public.med_post_identity() returns trigger language plpgsql security definer set search_path='' as $$
begin
  new.author := auth.uid();
  new.created := now();
  new.hidden := false;
  select left(coalesce(nullif(btrim(raw_user_meta_data->>'alias'),''),'Estudiante'),40) into new.name from auth.users where id=auth.uid();
  if new.kind='reply' and not exists(select 1 from public.med_posts p where p.id=new.parent and p.kind='forum' and p.category=new.category and not p.hidden) then raise exception 'Tema de discusión no válido'; end if;
  return new;
end $$;
drop trigger if exists med_post_identity on public.med_posts;
create trigger med_post_identity before insert on public.med_posts for each row execute function public.med_post_identity();
alter table public.med_admins enable row level security;
alter table public.med_posts enable row level security;
alter table public.med_reports enable row level security;
revoke all on public.med_admins from anon,authenticated;
revoke all on public.med_posts from anon,authenticated;
revoke all on public.med_reports from anon,authenticated;
grant select on public.med_posts to anon,authenticated;
grant insert(author,kind,category,parent,title,body) on public.med_posts to authenticated;
grant select,insert on public.med_reports to authenticated;
grant usage on sequence public.med_posts_id_seq, public.med_reports_id_seq to authenticated;
drop policy if exists med_read_posts on public.med_posts;
create policy med_read_posts on public.med_posts for select to anon,authenticated using (not hidden);
drop policy if exists med_insert_posts on public.med_posts;
create policy med_insert_posts on public.med_posts for insert to authenticated with check (author=auth.uid() and not hidden);
drop policy if exists med_report_insert on public.med_reports;
create policy med_report_insert on public.med_reports for insert to authenticated with check (reporter=auth.uid());
drop policy if exists med_admin_reports on public.med_reports;
create policy med_admin_reports on public.med_reports for select to authenticated using (public.med_is_admin());
create or replace function public.med_hide_post(target_id bigint) returns void language plpgsql security definer set search_path='' as $$
begin if not public.med_is_admin() then raise exception 'No autorizado'; end if; update public.med_posts set hidden=true where id=target_id or parent=target_id; end $$;
revoke all on function public.med_hide_post(bigint) from public;
grant execute on function public.med_hide_post(bigint) to authenticated;
-- Administrador: desde SQL Editor y tras registrar la cuenta, obtener el UUID
-- del usuario en Authentication > Users e insertarlo explícitamente:
-- insert into public.med_admins(user_id) values ('UUID-DE-LA-CUENTA');
