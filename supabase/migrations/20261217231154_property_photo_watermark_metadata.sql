-- Track private originals and derived watermarked versions without replacing source files.
alter table public.property_photos add column if not exists original_storage_path text;
alter table public.property_photos add column if not exists watermark_version text;
alter table public.property_photos add column if not exists watermarked_at timestamptz;
create unique index if not exists property_photo_original_path_unique on public.property_photos(original_storage_path) where original_storage_path is not null;

-- Preserve the project's existing RLS policy model while allowing admins to write watermark metadata.
-- These are column-level privileges; anon/authenticated permissions for unrelated fields are unchanged.
grant select (id, property_id, storage_path, original_storage_path, watermark_version, watermarked_at, alt_text, is_main, sort_order, created_at) on public.property_photos to anon, authenticated;
grant insert (property_id, storage_path, original_storage_path, watermark_version, watermarked_at, alt_text, is_main, sort_order) on public.property_photos to authenticated;
grant update (storage_path, original_storage_path, watermark_version, watermarked_at) on public.property_photos to authenticated;
