-- BM-IMMOBILIER initial schema. Apply only to the explicitly approved project zregwpbbgfjewsnskpbq.
create extension if not exists pgcrypto;
create table if not exists public.administrators (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
create table if not exists public.properties (
  id uuid primary key default gen_random_uuid(),
  reference text not null unique check (length(reference) between 2 and 32),
  title text not null check (length(title) between 5 and 180),
  transaction text not null check (transaction in ('Vente','Location')),
  category text not null check (category in ('Appartement','Villa','Maison','Duplex','Triplex','Bureau','Local commercial','Local industriel','Dépôt','Terrain constructible','Terrain agricole','Autre')),
  price numeric(14,2) not null check (price >= 0), price_label text,
  governorate text not null, city text not null, neighborhood text, address text,
  surface numeric(10,2) check (surface is null or surface >= 0), bedrooms smallint check (bedrooms is null or bedrooms >= 0), bathrooms smallint check (bathrooms is null or bathrooms >= 0), floor smallint,
  description text not null default '', features text[] not null default '{}',
  status text not null default 'draft' check (status in ('draft','published','rented','sold','archived')),
  created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.property_photos (
  id uuid primary key default gen_random_uuid(), property_id uuid not null references public.properties(id) on delete cascade,
  storage_path text not null unique, alt_text text, is_main boolean not null default false,
  sort_order integer not null default 0, created_at timestamptz not null default now()
);
create table if not exists public.inquiries (
  id uuid primary key default gen_random_uuid(), property_id uuid references public.properties(id) on delete set null,
  name text not null check (length(name) between 2 and 120), phone text not null check (length(phone) between 6 and 30),
  email text check (email is null or length(email) <= 254), message text not null check (length(message) between 10 and 2000),
  processed boolean not null default false, created_at timestamptz not null default now()
);
create table if not exists public.agency_settings (
  id boolean primary key default true check (id), agency_name text not null default 'BM-IMMOBILIER', telephone text, whatsapp text, email text, address text,
  social_links jsonb not null default '{}'::jsonb, updated_at timestamptz not null default now()
);
create index if not exists properties_public_search_idx on public.properties(status, transaction, category, governorate, city, price);
create index if not exists properties_created_idx on public.properties(created_at desc);
create index if not exists photos_property_order_idx on public.property_photos(property_id, sort_order);
create index if not exists inquiries_created_idx on public.inquiries(created_at desc);
create or replace function public.is_agency_admin() returns boolean language sql stable security definer set search_path = '' as $$ select exists (select 1 from public.administrators a where a.user_id = (select auth.uid())) $$;
revoke all on function public.is_agency_admin() from public;
grant execute on function public.is_agency_admin() to anon, authenticated;
create or replace function public.touch_updated_at() returns trigger language plpgsql set search_path = '' as $$ begin new.updated_at = now(); return new; end $$;
drop trigger if exists properties_touch on public.properties;
create trigger properties_touch before update on public.properties for each row execute function public.touch_updated_at();
drop trigger if exists settings_touch on public.agency_settings;
create trigger settings_touch before update on public.agency_settings for each row execute function public.touch_updated_at();
alter table public.administrators enable row level security;
alter table public.properties enable row level security;
alter table public.property_photos enable row level security;
alter table public.inquiries enable row level security;
alter table public.agency_settings enable row level security;
create policy "Admins read administrators" on public.administrators for select to authenticated using (public.is_agency_admin());
create policy "Public read published properties" on public.properties for select to anon, authenticated using (status = 'published' or public.is_agency_admin());
create policy "Admins insert properties" on public.properties for insert to authenticated with check (public.is_agency_admin());
create policy "Admins update properties" on public.properties for update to authenticated using (public.is_agency_admin()) with check (public.is_agency_admin());
create policy "Admins delete properties" on public.properties for delete to authenticated using (public.is_agency_admin());
create policy "Public read photos of published properties" on public.property_photos for select to anon, authenticated using (exists(select 1 from public.properties p where p.id = property_id and p.status = 'published') or public.is_agency_admin());
create policy "Admins manage photos" on public.property_photos for all to authenticated using (public.is_agency_admin()) with check (public.is_agency_admin());
create policy "Visitors submit inquiries" on public.inquiries for insert to anon, authenticated with check (length(name) between 2 and 120 and length(phone) between 6 and 30 and length(message) between 10 and 2000 and (property_id is null or exists(select 1 from public.properties p where p.id = property_id and p.status = 'published')));
create policy "Admins manage inquiries" on public.inquiries for all to authenticated using (public.is_agency_admin()) with check (public.is_agency_admin());
create policy "Public read agency contacts" on public.agency_settings for select to anon, authenticated using (true);
create policy "Admins manage agency settings" on public.agency_settings for all to authenticated using (public.is_agency_admin()) with check (public.is_agency_admin());
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values ('property-photos','property-photos',false,12582912,array['image/jpeg','image/png','image/webp']) on conflict(id) do nothing;
create policy "Read photos for published properties" on storage.objects for select to anon, authenticated using (bucket_id = 'property-photos' and (public.is_agency_admin() or exists(select 1 from public.property_photos ph join public.properties p on p.id=ph.property_id where ph.storage_path=name and p.status='published')));
create policy "Admins upload property photos" on storage.objects for insert to authenticated with check (bucket_id='property-photos' and public.is_agency_admin() and (storage.extension(name) in ('jpg','jpeg','png','webp')));
create policy "Admins update property photos" on storage.objects for update to authenticated using (bucket_id='property-photos' and public.is_agency_admin()) with check (bucket_id='property-photos' and public.is_agency_admin());
create policy "Admins delete property photos" on storage.objects for delete to authenticated using (bucket_id='property-photos' and public.is_agency_admin());
