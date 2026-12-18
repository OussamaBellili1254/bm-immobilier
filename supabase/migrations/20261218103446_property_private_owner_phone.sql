-- Keep owner phone outside the publicly readable properties table.
create table if not exists public.property_private_contacts (
  property_id uuid primary key references public.properties(id) on delete cascade,
  owner_phone text not null check (length(btrim(owner_phone)) between 1 and 40),
  updated_at timestamptz not null default now()
);

alter table public.property_private_contacts enable row level security;
revoke all on public.property_private_contacts from public, anon, authenticated;
grant select, insert, update, delete on public.property_private_contacts to authenticated;
create policy "Agency admins manage private owner contacts"
  on public.property_private_contacts for all to authenticated
  using (public.is_agency_admin())
  with check (public.is_agency_admin());
