-- Template for adding one real route. Copy it into the Supabase SQL editor,
-- fill in the values, and run it. Everything happens in one transaction, so
-- a mistake leaves nothing half-added.
--
-- Coordinates: in Google Maps, long-press the stop and copy the
-- "lat, lng" numbers it shows.

begin;

-- 1. The route. id: lowercase words joined by hyphens.
insert into public.routes (id, name, color_hex)
values ('from-to', 'From – To', '#6A1B9A');

-- 2. Any stops that are not in the stops table yet. Check first with:
--      select id, name, lat, lng from public.stops order by name;
insert into public.stops (name, lat, lng) values
  ('First stop name', 0.0, 0.0),
  ('Next stop name',  0.0, 0.0);

-- 3. The stops in travel order, starting at 0. Uses stop names, so each
--    name here must match exactly one row in public.stops.
insert into public.route_stops (route_id, position, stop_id)
select 'from-to', v.position, s.id
from (values
  (0, 'First stop name'),
  (1, 'Next stop name')
) as v (position, stop_name)
join public.stops s on s.name = v.stop_name;

commit;
