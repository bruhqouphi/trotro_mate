import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:trotro_mate/data/route_repository.dart';
import 'package:trotro_mate/data/sample_routes.dart';
import 'package:trotro_mate/data/supabase_routes.dart';
import 'package:trotro_mate/map/route_geojson.dart';
import 'package:trotro_mate/models/trotro_route.dart';
import 'package:trotro_mate/state/route_providers.dart';

void main() {
  group('route GeoJSON', () {
    test('one line per route, coordinates in [lng, lat] order', () {
      final geo = routesToGeoJson(sampleRoutes);
      final features = geo['features'] as List;
      expect(features, hasLength(sampleRoutes.length));

      final first = features.first as Map;
      final coords = (first['geometry'] as Map)['coordinates'] as List;
      final stop = sampleRoutes.first.stops.first;
      expect(coords.first, [stop.lng, stop.lat]);
    });

    test('every stop is a point and the ends are marked as terminals', () {
      final features = stopsToGeoJson(sampleRoutes)['features'] as List;
      final total = sampleRoutes.fold<int>(0, (n, r) => n + r.stops.length);
      expect(features, hasLength(total));

      final route = sampleRoutes.first;
      final mine = features
          .cast<Map>()
          .where((f) => (f['properties'] as Map)['route_id'] == route.id)
          .map((f) => (f['properties'] as Map)['terminal'])
          .toList();
      expect(mine.first, isTrue);
      expect(mine.last, isTrue);
      expect(mine.sublist(1, mine.length - 1), everyElement(isFalse));
    });

    test('feature ids map back to their route', () {
      expect(routeIdFromFeatureId(routeFeatureId('a-b')), 'a-b');
      expect(routeIdFromFeatureId(stopFeatureId('a-b', 3)), 'a-b');
      expect(routeIdFromFeatureId('something-else'), isNull);
    });

    test('route ids are unique and every route has two or more stops', () {
      final ids = sampleRoutes.map((r) => r.id).toSet();
      expect(ids, hasLength(sampleRoutes.length));
      for (final r in sampleRoutes) {
        expect(r.stops.length, greaterThanOrEqualTo(2), reason: r.id);
      }
    });
  });

  group('Supabase rows', () {
    Map<String, dynamic> row(String id, List<(int, String?)> stops) => {
      'id': id,
      'name': 'Route $id',
      'color_hex': '#123456',
      'route_stops': [
        for (final (pos, name) in stops)
          {
            'position': pos,
            'stops': name == null
                ? null
                : {'name': name, 'lat': 6, 'lng': -1.5},
          },
      ],
    };

    test('stops are ordered by position, whatever order they arrive in', () {
      final routes = parseSupabaseRoutes([
        row('a', [(2, 'C'), (0, 'A'), (1, 'B')]),
      ]);
      expect(routes.single.stops.map((s) => s.name), ['A', 'B', 'C']);
      expect(routes.single.colorHex, '#123456');
    });

    test('whole-number coordinates are read as doubles', () {
      final stop = parseSupabaseRoutes([
        row('a', [(0, 'A'), (1, 'B')]),
      ]).single.stops.first;
      expect(stop.lat, 6.0);
      expect(stop.lng, -1.5);
    });

    test('routes with fewer than two drawable stops are skipped', () {
      final routes = parseSupabaseRoutes([
        row('none', []),
        row('one', [(0, 'A')]),
        row('hidden-stop', [(0, 'A'), (1, null)]),
        row('ok', [(0, 'A'), (1, 'B')]),
      ]);
      expect(routes.map((r) => r.id), ['ok']);
    });
  });

  test('routes survive the JSON round trip used by the offline cache', () {
    final original = sampleRoutes.first;
    final copy = TrotroRoute.fromJson(
      jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>,
    );
    expect(copy.id, original.id);
    expect(copy.name, original.name);
    expect(copy.colorHex, original.colorHex);
    expect(
      copy.stops.map((s) => (s.name, s.lat, s.lng)),
      original.stops.map((s) => (s.name, s.lat, s.lng)),
    );
  });

  test('without Supabase the repository returns the sample routes', () async {
    final snapshot = await RouteRepository().load();
    expect(snapshot.source, RouteSource.sample);
    expect(snapshot.routes, sampleRoutes);
  });

  test('selecting a route exposes it, clearing it returns null', () async {
    final container = ProviderContainer(
      overrides: [
        routeRepositoryProvider.overrideWithValue(RouteRepository()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(routesProvider.future);

    expect(container.read(selectedRouteProvider), isNull);
    container.read(selectedRouteIdProvider.notifier).select('adum-santasi');
    expect(container.read(selectedRouteProvider)?.name, 'Adum – Santasi');
    container.read(selectedRouteIdProvider.notifier).select(null);
    expect(container.read(selectedRouteProvider), isNull);
  });
}
