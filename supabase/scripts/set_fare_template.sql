-- Template for recording or updating fares on a route. Copy it into the
-- Supabase SQL editor, fill in the values, and run it.
--
-- Stops are given by name, in either order: the fare applies both ways.
-- Amounts are in pesewas: GH₵ 7.50 is 750. Running it again for the same
-- pair replaces the old fare.
--
-- To check a route's stops first:
--   select rs.position, s.name from public.route_stops rs
--   join public.stops s on s.id = rs.stop_id
--   where rs.route_id = 'from-to' order by rs.position;

insert into public.route_fares
  (route_id, from_position, to_position, fare_pesewas, effective_from)
select
  v.route_id,
  least(a.position, b.position),
  greatest(a.position, b.position),
  v.fare_pesewas,
  v.effective_from::date
from (values
  -- route id,  from stop,          to stop,          pesewas, effective from
  ('from-to', 'First stop name', 'Last stop name', 700, '2026-12-01')
) as v (route_id, from_stop, to_stop, fare_pesewas, effective_from)
join public.stops sa on sa.name = v.from_stop
join public.stops sb on sb.name = v.to_stop
join public.route_stops a on a.route_id = v.route_id and a.stop_id = sa.id
join public.route_stops b on b.route_id = v.route_id and b.stop_id = sb.id
on conflict (route_id, from_position, to_position) do update
  set fare_pesewas = excluded.fare_pesewas,
      effective_from = excluded.effective_from;

-- If this reports "INSERT 0 0", a route id or stop name didn't match.
