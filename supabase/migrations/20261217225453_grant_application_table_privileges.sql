-- RLS policies are row-level filters; PostgREST roles also require explicit table privileges.
grant select on public.properties, public.property_photos to anon, authenticated;
grant insert, update, delete on public.properties to authenticated;
grant insert, update, delete on public.property_photos to authenticated;
grant insert on public.inquiries to anon, authenticated;
grant select, update, delete on public.inquiries to authenticated;
grant select on public.administrators to authenticated;
grant select on public.agency_settings to anon, authenticated;
grant insert, update on public.agency_settings to authenticated;
