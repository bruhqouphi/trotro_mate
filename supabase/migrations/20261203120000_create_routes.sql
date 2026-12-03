-- Trotro routes: stops, routes, and the ordered list of stops on each route.
--
-- The app only reads these tables (with the publishable/anon key). Add and
-- edit data from the Supabase dashboard or the SQL editor, which bypass RLS.

create table public.stops (
  id         uuid primary key default gen_random_uuid(),
  name       text not null check (length(trim(name)) > 0),
  lat        double precision not null check (lat between -90 and 90),
  lng        double precision not null check (lng between -180 and 180),
  created_at timestamptz not null default now()
);

comment on table public.stops is
  'A place where trotros pick up or drop off. One row per physical stop; routes share stops.';

create table public.routes (
  -- Readable slug such as 'kejetia-knust'; the app uses it as the route id.
  id         text primary key check (id ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  name       text not null check (length(trim(name)) > 0),
  color_hex  text not null default '#E65100' check (color_hex ~ '^#[0-9A-Fa-f]{6}$'),
  is_active  boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on column public.routes.is_active is
  'Inactive routes are hidden from the app but kept in the database.';

create table public.route_stops (
  route_id text not null references public.routes (id) on delete cascade,
  -- 0 for the starting terminal, counting up in travel order.
  position integer not null check (position >= 0),
  stop_id  uuid not null references public.stops (id) on delete restrict,
  primary key (route_id, position)
);

create index route_stops_stop_id_idx on public.route_stops (stop_id);

-- Keep routes.updated_at current.
create function public.set_updated_at() returns trigger
language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger routes_set_updated_at
  before update on public.routes
  for each row execute function public.set_updated_at();

-- Read-only access for the app. No insert/update/delete policies, so the
-- publishable key cannot change anything.
alter table public.stops       enable row level security;
alter table public.routes      enable row level security;
alter table public.route_stops enable row level security;

create policy "Anyone can read stops"
  on public.stops for select to anon, authenticated using (true);

create policy "Anyone can read active routes"
  on public.routes for select to anon, authenticated using (is_active);

create policy "Anyone can read stops of active routes"
  on public.route_stops for select to anon, authenticated
  using (exists (
    select 1 from public.routes r where r.id = route_id and r.is_active
  ));
