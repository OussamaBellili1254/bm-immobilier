-- Seed the explicitly provided BM-IMMOBILIER contact details.
-- Run only against the owner-confirmed BM-IMMOBILIER Supabase project.
insert into public.agency_settings(id, agency_name, telephone, whatsapp, email, address)
values (true, 'BM-IMMOBILIER', '+216 58 728 474', '+216 58 728 474', 'agenceimmobilierebm@gmail.com', 'CAÏD M''hamed, Sfax Medina, Tunisia, 3039')
on conflict (id) do update set agency_name=excluded.agency_name, telephone=excluded.telephone, whatsapp=excluded.whatsapp, email=excluded.email, address=excluded.address;
