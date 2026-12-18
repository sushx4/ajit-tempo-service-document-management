-- Ajit Tempo Service database setup
-- Run in Supabase > SQL Editor > New query.

create table if not exists public.vehicles (
  id uuid primary key,
  vehicle_no text not null,
  vehicle_name text,
  driver text,
  phone text,
  notes text,
  "rcExpiry" date,
  "insuranceExpiry" date,
  "qcExpiry" date,
  "fitnessExpiry" date,
  "permitExpiry" date,
  "rcLifetime" boolean not null default false,
  "permitLifetime" boolean not null default false,
  documents jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now()
);

-- Safe upgrades if the table already existed from the previous version.
alter table public.vehicles add column if not exists "rcExpiry" date;
alter table public.vehicles add column if not exists "insuranceExpiry" date;
alter table public.vehicles add column if not exists "qcExpiry" date;
alter table public.vehicles add column if not exists "fitnessExpiry" date;
alter table public.vehicles add column if not exists "permitExpiry" date;
alter table public.vehicles add column if not exists "rcLifetime" boolean not null default false;
alter table public.vehicles add column if not exists "permitLifetime" boolean not null default false;
alter table public.vehicles add column if not exists documents jsonb not null default '[]'::jsonb;

alter table public.vehicles enable row level security;

-- NO-LOGIN DEMO POLICIES: anyone with the app URL and public key can access records.
drop policy if exists "Public can read vehicles" on public.vehicles;
create policy "Public can read vehicles" on public.vehicles for select to anon, authenticated using (true);
drop policy if exists "Public can add vehicles" on public.vehicles;
create policy "Public can add vehicles" on public.vehicles for insert to anon, authenticated with check (true);
drop policy if exists "Public can update vehicles" on public.vehicles;
create policy "Public can update vehicles" on public.vehicles for update to anon, authenticated using (true) with check (true);
drop policy if exists "Public can delete vehicles" on public.vehicles;
create policy "Public can delete vehicles" on public.vehicles for delete to anon, authenticated using (true);

insert into storage.buckets (id, name, public)
values ('vehicle-documents', 'vehicle-documents', true)
on conflict (id) do update set public = true;

drop policy if exists "Public can view vehicle documents" on storage.objects;
create policy "Public can view vehicle documents" on storage.objects for select to anon, authenticated using (bucket_id = 'vehicle-documents');
drop policy if exists "Public can upload vehicle documents" on storage.objects;
create policy "Public can upload vehicle documents" on storage.objects for insert to anon, authenticated with check (bucket_id = 'vehicle-documents');
drop policy if exists "Public can delete vehicle documents" on storage.objects;
create policy "Public can delete vehicle documents" on storage.objects for delete to anon, authenticated using (bucket_id = 'vehicle-documents');
