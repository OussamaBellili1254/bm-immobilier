-- Update the public agency display name after the approved Jackpot Immo rebrand.
update public.agency_settings
set agency_name = 'Jackpot Immo', updated_at = now()
where id = true;
