import '../models/trotro_route.dart';

/// The PostgREST select for [parseSupabaseRoutes]: each route with its
/// ordered stops and its fares embedded.
const supabaseRoutesSelect =
    'id, name, color_hex, '
    'route_stops(position, stops(id, name, lat, lng)), '
    'route_fares(from_position, to_position, fare_pesewas, effective_from)';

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

    // Positions can have gaps (0, 1, 3) and a stop can be hidden from the
    // app, so map each database position to its index in `stops`.
    final stops = <Stop>[];
    final indexOfPosition = <int, int>{};
    for (final link in links) {
      if (link['stops'] case final Map<dynamic, dynamic> stop) {
        indexOfPosition[link['position'] as int] = stops.length;
        stops.add(Stop.fromJson(stop.cast<String, dynamic>()));
      }
    }
    if (stops.length < 2) continue;

    final fares = <Fare>[];
    for (final f in (row['route_fares'] as List? ?? const [])) {
      final fare = (f as Map).cast<String, dynamic>();
      final from = indexOfPosition[fare['from_position']];
      final to = indexOfPosition[fare['to_position']];
      if (from == null || to == null || from == to) continue;
      final effective = fare['effective_from'] as String?;
      fares.add(
        Fare(
          fromIndex: from < to ? from : to,
          toIndex: from < to ? to : from,
          pesewas: fare['fare_pesewas'] as int,
          effectiveFrom: effective == null ? null : DateTime.parse(effective),
        ),
      );
    }

    routes.add(
      TrotroRoute(
        id: row['id'] as String,
        name: row['name'] as String,
        colorHex: row['color_hex'] as String,
        stops: stops,
        fares: fares,
      ),
    );
  }
  return routes;
}
