-- SBBK Digital starter schema for Supabase.
-- Run in Supabase SQL Editor. Review with your administrator before production.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  phone text,
  created_at timestamptz not null default now()
);

create table if not exists public.admin_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('admin','editor','finance')),
  created_at timestamptz not null default now()
);

create table if not exists public.announcements (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  body text not null,
  category text not null default 'Umum',
  is_published boolean not null default false,
  created_by uuid references auth.users(id),
  published_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

create table if not exists public.lectures (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  speaker text,
  session text not null default 'Maghrib',
  starts_at timestamptz not null,
  venue text default 'Surau Bandar Baru Klang',
  is_published boolean not null default false,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);

create table if not exists public.events (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text,
  starts_at timestamptz not null,
  venue text,
  capacity integer check (capacity is null or capacity > 0),
  is_published boolean not null default false,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);

create table if not exists public.registrations (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references public.events(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  status text not null default 'registered' check (status in ('registered','cancelled','attended')),
  created_at timestamptz not null default now(),
  unique(event_id, user_id)
);

create table if not exists public.donations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id),
  donor_name text,
  amount_sen integer not null check (amount_sen > 0),
  purpose text not null default 'Infaq umum',
  payment_status text not null default 'pending' check (payment_status in ('pending','paid','failed','refunded')),
  created_at timestamptz not null default now()
);

create table if not exists public.payment_transactions (
  id uuid primary key default gen_random_uuid(),
  donation_id uuid not null references public.donations(id) on delete cascade,
  provider text not null,
  provider_reference text unique,
  provider_status text,
  verified_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.push_subscriptions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  endpoint text not null unique,
  subscription jsonb not null,
  created_at timestamptz not null default now()
);

create table if not exists public.surau_settings (
  id integer primary key default 1 check (id = 1),
  surau_name text not null default 'Surau Bandar Baru Klang',
  address text,
  contact_phone text,
  updated_at timestamptz not null default now()
);
insert into public.surau_settings (id) values (1) on conflict (id) do nothing;

-- Helper function: role checks are performed in the database, not by hiding UI.
create or replace function public.has_role(required_roles text[])
returns boolean
language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.admin_roles
    where user_id = auth.uid() and role = any(required_roles)
  );
$$;

alter table public.profiles enable row level security;
alter table public.admin_roles enable row level security;
alter table public.announcements enable row level security;
alter table public.lectures enable row level security;
alter table public.events enable row level security;
alter table public.registrations enable row level security;
alter table public.donations enable row level security;
alter table public.payment_transactions enable row level security;
alter table public.push_subscriptions enable row level security;
alter table public.surau_settings enable row level security;

-- Public can read published content.
create policy "public read published announcements" on public.announcements for select using (is_published = true or public.has_role(array['admin','editor']));
create policy "admins manage announcements" on public.announcements for all using (public.has_role(array['admin','editor'])) with check (public.has_role(array['admin','editor']));
create policy "public read published lectures" on public.lectures for select using (is_published = true or public.has_role(array['admin','editor']));
create policy "admins manage lectures" on public.lectures for all using (public.has_role(array['admin','editor'])) with check (public.has_role(array['admin','editor']));
create policy "public read published events" on public.events for select using (is_published = true or public.has_role(array['admin','editor']));
create policy "admins manage events" on public.events for all using (public.has_role(array['admin','editor'])) with check (public.has_role(array['admin','editor']));

-- Profiles: members can read/update their own record. Admin can read all.
create policy "read own profile or admin" on public.profiles for select using (auth.uid() = id or public.has_role(array['admin']));
create policy "update own profile" on public.profiles for update using (auth.uid() = id) with check (auth.uid() = id);
create policy "insert own profile" on public.profiles for insert with check (auth.uid() = id);

-- Do not allow ordinary users to grant themselves roles.
create policy "admins read roles" on public.admin_roles for select using (auth.uid() = user_id or public.has_role(array['admin']));
create policy "only admins manage roles" on public.admin_roles for all using (public.has_role(array['admin'])) with check (public.has_role(array['admin']));

create policy "members read own registrations" on public.registrations for select using (auth.uid() = user_id or public.has_role(array['admin','editor']));
create policy "members create own registrations" on public.registrations for insert with check (auth.uid() = user_id);
create policy "members cancel own registrations" on public.registrations for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "admins manage registrations" on public.registrations for all using (public.has_role(array['admin','editor'])) with check (public.has_role(array['admin','editor']));

create policy "members read own donations" on public.donations for select using (auth.uid() = user_id or public.has_role(array['admin','finance']));
create policy "members create donations" on public.donations for insert with check (auth.uid() = user_id or user_id is null);
create policy "finance manage donations" on public.donations for all using (public.has_role(array['admin','finance'])) with check (public.has_role(array['admin','finance']));

create policy "finance read payment transactions" on public.payment_transactions for select using (public.has_role(array['admin','finance']));
create policy "server manages payment transactions" on public.payment_transactions for all using (public.has_role(array['admin','finance'])) with check (public.has_role(array['admin','finance']));

create policy "members manage own push subscriptions" on public.push_subscriptions for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "public read surau settings" on public.surau_settings for select using (true);
create policy "admins manage surau settings" on public.surau_settings for all using (public.has_role(array['admin'])) with check (public.has_role(array['admin']));

-- Create profile row automatically when a new auth user signs up.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, coalesce(new.raw_user_meta_data->>'full_name',''));
  return new;
end;
$$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

-- IMPORTANT:
-- Add the first admin manually after creating that user's Auth account:
-- insert into public.admin_roles (user_id, role)
-- values ('AUTH-USER-UUID-HERE', 'admin');
-- Never expose Supabase service-role keys in browser code.
