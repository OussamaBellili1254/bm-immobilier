-- Limit saved amenity labels to the approved French-only values.
alter table public.properties add constraint properties_features_french_allowed check (
  features <@ array[
    'Balcon','Terrasse','Piscine','Jardin','Parking','Garage','Ascenseur',
    'Chauffage central','Climatisation','Cuisine équipée','Dressing',
    'Suite parentale','Meublé','Vue dégagée','Caméras de surveillance'
  ]::text[]
);
