# Supabase setup

The app reads trotro routes from three tables: `routes`, `stops` and
`route_stops` (the stops of each route, in order). It only reads them; you
add and edit routes from the Supabase dashboard.

## 1. Create the tables

In your Supabase project, open **SQL Editor** and run each file in
`migrations/`, oldest first:

1. `20261203120000_create_routes.sql`: routes, stops, route_stops
2. `20261203140000_create_route_fares.sql`: fares

## 2. Connect the app

Copy `config/supabase.example.json` to `config/supabase.json` and fill in
the values from **Project Settings → API Keys** in the Supabase dashboard:

- `SUPABASE_URL`: the project URL
- `SUPABASE_PUBLISHABLE_KEY`: the **publishable** key (`sb_publishable_…`),
  or the legacy `anon` key. Never the secret / `service_role` key.

`config/supabase.json` is git-ignored. Run the app with it:

```
flutter run --dart-define-from-file=config/supabase.json
```

Without it the app shows built-in sample routes and says so.

## 3. Add routes

Use `scripts/add_route_template.sql`: fill in the route, any new stops, and
the order of stops, then run it in the SQL editor.

## 4. Add fares

Use `scripts/set_fare_template.sql`. A fare belongs to a pair of stops on
one route and applies in both directions; amounts are in pesewas (GH₵ 7.50
is `750`). Running it again for the same pair replaces the fare, so update
`effective_from` when prices change. Pairs with no fare show "Fare not
recorded" in the app; it never estimates one.

## Sample data

To try the app before real data exists, `seed/sample_routes.sql` loads the
three placeholder routes. Their coordinates are estimates; delete them once
real routes go in:

```sql
delete from public.routes where id in ('kejetia-knust', 'adum-santasi', 'kejetia-tafo');
-- then remove stops no route uses:
delete from public.stops s
where not exists (select 1 from public.route_stops rs where rs.stop_id = s.id);
```

## Offline

After each successful download the app saves the routes on the phone. With
no connection it shows that saved copy and says when it was saved.
