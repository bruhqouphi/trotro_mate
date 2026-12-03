-- Fares between pairs of stops on a route. One row per pair; the same fare
-- applies in both directions, so from_position is always the lower one.
--
-- Positions refer to route_stops, so a fare goes away with either of its
-- stops and follows them if positions are renumbered.

create table public.route_fares (
  route_id       text not null,
  from_position  integer not null,
  to_position    integer not null,
  -- Whole pesewas (GH₵ 1 = 100), to avoid rounding errors.
  fare_pesewas   integer not null check (fare_pesewas > 0),
  -- When this fare started applying. Update it when the fare changes.
  effective_from date not null default current_date,
  updated_at     timestamptz not null default now(),
  primary key (route_id, from_position, to_position),
  check (from_position < to_position),
  foreign key (route_id, from_position)
    references public.route_stops (route_id, position)
    on update cascade on delete cascade,
  foreign key (route_id, to_position)
    references public.route_stops (route_id, position)
    on update cascade on delete cascade
);

create trigger route_fares_set_updated_at
  before update on public.route_fares
  for each row execute function public.set_updated_at();

alter table public.route_fares enable row level security;

create policy "Anyone can read fares of active routes"
  on public.route_fares for select to anon, authenticated
  using (exists (
    select 1 from public.routes r where r.id = route_id and r.is_active
  ));
