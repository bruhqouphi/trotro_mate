-- PLACEHOLDER DATA, for testing the app against a fresh database only.
--
-- Same three routes as lib/data/sample_routes.dart. Coordinates are
-- estimates and are NOT surveyed, and the fares are made up. Do not load this into a database that
-- holds real routes: delete these rows once real data goes in.
--
-- Run once, after the migration, in the Supabase SQL editor.

begin;

insert into public.routes (id, name, color_hex) values
  ('kejetia-knust', 'Kejetia – KNUST', '#E65100'),
  ('adum-santasi',  'Adum – Santasi',  '#1565C0'),
  ('kejetia-tafo',  'Kejetia – Tafo',  '#2E7D32');

insert into public.stops (name, lat, lng) values
  ('Kejetia',         6.6970, -1.6235),
  ('Asafo',           6.6855, -1.6150),
  ('Amakom',          6.6870, -1.6075),
  ('Anloga Junction', 6.6880, -1.5930),
  ('Tech Junction',   6.6840, -1.5760),
  ('KNUST',           6.6745, -1.5716),
  ('Adum',            6.6905, -1.6255),
  ('Bantama',         6.6990, -1.6370),
  ('Santasi',         6.6630, -1.6480),
  ('Suame',           6.7230, -1.6250),
  ('Tafo',            6.7350, -1.6060);

-- Matches stops by name, so it assumes the names above are unique in the table.
insert into public.route_stops (route_id, position, stop_id)
select v.route_id, v.position, s.id
from (values
  ('kejetia-knust', 0, 'Kejetia'),
  ('kejetia-knust', 1, 'Asafo'),
  ('kejetia-knust', 2, 'Amakom'),
  ('kejetia-knust', 3, 'Anloga Junction'),
  ('kejetia-knust', 4, 'Tech Junction'),
  ('kejetia-knust', 5, 'KNUST'),
  ('adum-santasi',  0, 'Adum'),
  ('adum-santasi',  1, 'Bantama'),
  ('adum-santasi',  2, 'Santasi'),
  ('kejetia-tafo',  0, 'Kejetia'),
  ('kejetia-tafo',  1, 'Suame'),
  ('kejetia-tafo',  2, 'Tafo')
) as v (route_id, position, stop_name)
join public.stops s on s.name = v.stop_name;

-- Made-up fares (pesewas), matching lib/data/sample_routes.dart. Needs the
-- route_fares migration.
insert into public.route_fares (route_id, from_position, to_position, fare_pesewas) values
  ('kejetia-knust', 0, 5, 700),
  ('kejetia-knust', 0, 3, 500),
  ('kejetia-knust', 3, 5, 400),
  ('adum-santasi',  0, 2, 600),
  ('kejetia-tafo',  0, 2, 650),
  ('kejetia-tafo',  0, 1, 450);

commit;
