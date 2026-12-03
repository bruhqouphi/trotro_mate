import '../models/trotro_route.dart';

/// The PostgREST select for [parseSupabaseRoutes]: each route with its
/// ordered stops embedded.
const supabaseRoutesSelect =
    'id, name, color_hex, route_stops(position, stops(name, lat, lng))';

/// Turns rows from the `routes` table (selected with [supabaseRoutesSelect])
/// into routes. Stops are put in `position` order here rather than trusting
/// the response order, and routes with fewer than two stops are left out
/// because they cannot be drawn.
List<TrotroRoute> parseSupabaseRoutes(List<dynamic> rows) {
  final routes = <TrotroRoute>[];
  for (final raw in rows) {
    final row = (raw as Map).cast<String, dynamic>();
    final links = [
      for (final l in (row['route_stops'] as List? ?? const []))
        (l as Map).cast<String, dynamic>(),
    ]..sort((a, b) => (a['position'] as int).compareTo(b['position'] as int));

    final stops = [
      for (final link in links)
        if (link['stops'] case final Map<dynamic, dynamic> stop)
          Stop.fromJson(stop.cast<String, dynamic>()),
    ];
    if (stops.length < 2) continue;

    routes.add(
      TrotroRoute(
        id: row['id'] as String,
        name: row['name'] as String,
        colorHex: row['color_hex'] as String,
        stops: stops,
      ),
    );
  }
  return routes;
}
