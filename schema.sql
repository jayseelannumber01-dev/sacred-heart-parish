-- Sacred Heart Church, Madhagondapalli
-- Run in Supabase SQL Editor. Review with your parish data/privacy lead before production.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  role text not null default 'volunteer' check (role in ('admin','volunteer','viewer')),
  created_at timestamptz not null default now()
);

create table if not exists public.families (
  id uuid primary key default gen_random_uuid(),
  family_code text unique,
  head_name text not null,
  phone text not null,
  house_name text,
  address text not null,
  village text default 'Madhagondapalli',
  anbiyam text,
  registered_on date,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.family_members (
  id uuid primary key default gen_random_uuid(),
  family_id uuid not null references public.families(id) on delete cascade,
  full_name text not null,
  relationship text,
  date_of_birth date,
  gender text,
  occupation text,
  marital_status text,
  member_status text not null default 'Living' check (member_status in ('Living','Deceased')),
  created_at timestamptz not null default now()
);

create table if not exists public.sacramental_records (
  id uuid primary key default gen_random_uuid(),
  member_id uuid not null references public.family_members(id) on delete cascade,
  sacrament_type text not null check (sacrament_type in ('Baptism','First Communion','Confirmation','Marriage','Anointing')),
  celebration_date date,
  church_name text,
  register_number text,
  notes text,
  entered_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);

create table if not exists public.anbiyams (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  coordinator_name text,
  coordinator_phone text,
  created_at timestamptz not null default now()
);

create or replace function public.make_family_code()
returns trigger language plpgsql as $$
begin
  if new.family_code is null then
    new.family_code := 'SHM-' || upper(substr(replace(gen_random_uuid()::text,'-',''),1,8));
  end if;
  new.updated_at := now();
  return new;
end; $$;

drop trigger if exists family_code_trigger on public.families;
create trigger family_code_trigger before insert or update on public.families
for each row execute function public.make_family_code();

create or replace function public.current_parish_role()
returns text language sql stable security definer set search_path = public as $$
  select role from public.profiles where id = auth.uid()
$$;

alter table public.profiles enable row level security;
alter table public.families enable row level security;
alter table public.family_members enable row level security;
alter table public.sacramental_records enable row level security;
alter table public.anbiyams enable row level security;

-- A signed-in user can see their own profile. Admins can manage all profiles.
create policy "profile self read" on public.profiles for select to authenticated
using (id = auth.uid() or public.current_parish_role() = 'admin');
create policy "admin profile manage" on public.profiles for all to authenticated
using (public.current_parish_role() = 'admin') with check (public.current_parish_role() = 'admin');

-- Parish staff can read and enter/update records. Only admins can delete.
create policy "staff read families" on public.families for select to authenticated
using (public.current_parish_role() in ('admin','volunteer','viewer'));
create policy "staff insert families" on public.families for insert to authenticated
with check (public.current_parish_role() in ('admin','volunteer'));
create policy "staff update families" on public.families for update to authenticated
using (public.current_parish_role() in ('admin','volunteer'))
with check (public.current_parish_role() in ('admin','volunteer'));
create policy "admin delete families" on public.families for delete to authenticated
using (public.current_parish_role() = 'admin');

create policy "staff read members" on public.family_members for select to authenticated
using (public.current_parish_role() in ('admin','volunteer','viewer'));
create policy "staff insert members" on public.family_members for insert to authenticated
with check (public.current_parish_role() in ('admin','volunteer'));
create policy "staff update members" on public.family_members for update to authenticated
using (public.current_parish_role() in ('admin','volunteer'))
with check (public.current_parish_role() in ('admin','volunteer'));
create policy "admin delete members" on public.family_members for delete to authenticated
using (public.current_parish_role() = 'admin');

create policy "staff read sacramental records" on public.sacramental_records for select to authenticated
using (public.current_parish_role() in ('admin','volunteer','viewer'));
create policy "staff insert sacramental records" on public.sacramental_records for insert to authenticated
with check (public.current_parish_role() in ('admin','volunteer'));
create policy "staff update sacramental records" on public.sacramental_records for update to authenticated
using (public.current_parish_role() in ('admin','volunteer'))
with check (public.current_parish_role() in ('admin','volunteer'));
create policy "admin delete sacramental records" on public.sacramental_records for delete to authenticated
using (public.current_parish_role() = 'admin');

create policy "staff read anbiyams" on public.anbiyams for select to authenticated
using (public.current_parish_role() in ('admin','volunteer','viewer'));
create policy "admin manage anbiyams" on public.anbiyams for all to authenticated
using (public.current_parish_role() = 'admin') with check (public.current_parish_role() = 'admin');

-- Admin setup: create a user in Supabase Authentication, then add their profile:
-- insert into public.profiles(id, full_name, role)
-- values ('AUTH_USER_UUID_HERE', 'Parish Administrator', 'admin');
-- Create volunteers similarly with role='volunteer'. Do not enable public sign-ups.
