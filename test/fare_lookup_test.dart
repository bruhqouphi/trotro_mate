import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:trotro_mate/data/supabase_routes.dart';
import 'package:trotro_mate/fares/fare_lookup.dart';
import 'package:trotro_mate/models/trotro_route.dart';

Stop _stop(String id) => Stop(id: id, name: id.toUpperCase(), lat: 6, lng: -1);

TrotroRoute _route(
  String id,
  List<String> stopIds, [
  List<Fare> fares = const [],
]) => TrotroRoute(
  id: id,
  name: id,
  colorHex: '#000000',
  stops: [for (final s in stopIds) _stop(s)],
  fares: fares,
);

void main() {
  group('findFares', () {
    final cheap = _route(
      'cheap',
      ['a', 'b', 'c'],
      [const Fare(fromIndex: 0, toIndex: 2, pesewas: 500)],
    );
    final dear = _route(
      'dear',
      ['a', 'x', 'c'],
      [const Fare(fromIndex: 0, toIndex: 2, pesewas: 800)],
    );
    final noFare = _route('no-fare', ['a', 'c']);
    final elsewhere = _route('elsewhere', ['p', 'q']);
    final all = [noFare, dear, elsewhere, cheap];

    test('finds only routes that serve both stops', () {
      final ids = findFares(all, 'a', 'c').map((o) => o.route.id);
      expect(ids, isNot(contains('elsewhere')));
      expect(ids, hasLength(3));
    });

    test('known fares first, cheapest first; unknown fares last', () {
      final ids = findFares(all, 'a', 'c').map((o) => o.route.id).toList();
      expect(ids, ['cheap', 'dear', 'no-fare']);
      expect(findFares(all, 'a', 'c').last.fare, isNull);
    });

    test('the fare is the same in the opposite direction', () {
      final there = findFares([cheap], 'a', 'c').single;
      final back = findFares([cheap], 'c', 'a').single;
      expect(back.fare?.pesewas, there.fare?.pesewas);
      expect(back.stopCount, 2);
    });

    test('a pair without a recorded fare is not guessed from another pair', () {
      final o = findFares([cheap], 'a', 'b').single;
      expect(o.fare, isNull);
    });

    test('the same stop twice, or no shared route, gives nothing', () {
      expect(findFares(all, 'a', 'a'), isEmpty);
      expect(findFares(all, 'a', 'p'), isEmpty);
    });
  });

  test('allStops lists a shared stop once, sorted by name', () {
    final stops = allStops([
      _route('one', ['c', 'a']),
      _route('two', ['a', 'b']),
    ]);
    expect(stops.map((s) => s.id), ['a', 'b', 'c']);
  });

  test('formatPesewas shows cedis with two decimals', () {
    expect(formatPesewas(750), 'GH₵ 7.50');
    expect(formatPesewas(1200), 'GH₵ 12.00');
  });

  group('fares from Supabase', () {
    Map<String, dynamic> row({
      required List<(int, String?)> stops,
      required List<(int, int, int)> fares,
    }) => {
      'id': 'r',
      'name': 'R',
      'color_hex': '#000000',
      'route_stops': [
        for (final (pos, id) in stops)
          {
            'position': pos,
            'stops': id == null
                ? null
                : {'id': id, 'name': id, 'lat': 6.0, 'lng': -1.0},
          },
      ],
      'route_fares': [
        for (final (from, to, p) in fares)
          {
            'from_position': from,
            'to_position': to,
            'fare_pesewas': p,
            'effective_from': '2026-12-01',
          },
      ],
    };

    test('positions with gaps map to the right stops', () {
      final route = parseSupabaseRoutes([
        row(stops: [(0, 'a'), (1, 'b'), (5, 'c')], fares: [(1, 5, 300)]),
      ]).single;
      final fare = route.fareBetween(1, 2);
      expect(fare?.pesewas, 300);
      expect(fare?.effectiveFrom, DateTime(2026, 12, 1));
    });

    test('a fare touching a hidden stop is dropped', () {
      final route = parseSupabaseRoutes([
        row(
          stops: [(0, 'a'), (1, null), (2, 'c')],
          fares: [(0, 1, 300), (0, 2, 600)],
        ),
      ]).single;
      expect(route.fares, hasLength(1));
      expect(route.fareBetween(0, 1)?.pesewas, 600); // a → c, now index 1
    });
  });

  test('fares survive the offline-cache JSON round trip', () {
    final route = _route(
      'r',
      ['a', 'b'],
      [
        Fare(
          fromIndex: 0,
          toIndex: 1,
          pesewas: 450,
          effectiveFrom: DateTime(2026, 11, 1),
        ),
      ],
    );
    final copy = TrotroRoute.fromJson(
      jsonDecode(jsonEncode(route.toJson())) as Map<String, dynamic>,
    );
    expect(copy.fareBetween(1, 0)?.pesewas, 450);
    expect(copy.fares.single.effectiveFrom, DateTime(2026, 11, 1));
    expect(copy.stops.first.id, 'a');
  });

  test('a cached route saved before stops had ids still loads', () {
    final old = TrotroRoute.fromJson({
      'id': 'r',
      'name': 'R',
      'colorHex': '#000000',
      'stops': [
        {'name': 'Adum', 'lat': 6.0, 'lng': -1.0},
        {'name': 'Santasi', 'lat': 6.1, 'lng': -1.1},
      ],
    });
    expect(old.stops.first.id, 'Adum');
    expect(old.fares, isEmpty);
  });
}
