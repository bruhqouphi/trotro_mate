# Supabase setup

The app reads trotro routes from three tables: `routes`, `stops` and
`route_stops` (the stops of each route, in order). It only reads them; you
add and edit routes from the Supabase dashboard.

## 1. Create the tables

In your Supabase project, open **SQL Editor**, paste in
`migrations/20261203120000_create_routes.sql` and run it.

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
