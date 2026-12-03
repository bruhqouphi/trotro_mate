import 'package:intl/intl.dart';

import '../models/trotro_route.dart';

/// One direct route that runs between the two chosen stops.
class FareOption {
  const FareOption({
    required this.route,
    required this.fromIndex,
    required this.toIndex,
    required this.fare,
  });

  final TrotroRoute route;
  final int fromIndex;
  final int toIndex;

  /// Null when no fare is recorded for this pair of stops.
  final Fare? fare;

  /// Stops passed on the way, not counting the one you board at.
  int get stopCount => (toIndex - fromIndex).abs();
}

/// Every route that stops at both [fromStopId] and [toStopId], in either
/// direction. Routes with a known fare come first, cheapest first; then the
/// rest by fewest stops. Only direct trips: no changing trotros.
List<FareOption> findFares(
  List<TrotroRoute> routes,
  String fromStopId,
  String toStopId,
) {
  if (fromStopId == toStopId) return const [];
  final options = <FareOption>[];
  for (final route in routes) {
    final from = route.stops.indexWhere((s) => s.id == fromStopId);
    final to = route.stops.indexWhere((s) => s.id == toStopId);
    if (from < 0 || to < 0) continue;
    options.add(
      FareOption(
        route: route,
        fromIndex: from,
        toIndex: to,
        fare: route.fareBetween(from, to),
      ),
    );
  }
  options.sort((a, b) {
    final fa = a.fare, fb = b.fare;
    if (fa != null && fb != null) {
      final byFare = fa.pesewas.compareTo(fb.pesewas);
      if (byFare != 0) return byFare;
    } else if (fa != null) {
      return -1;
    } else if (fb != null) {
      return 1;
    }
    return a.stopCount.compareTo(b.stopCount);
  });
  return options;
}

/// Every stop on any route, once each, sorted by name.
List<Stop> allStops(List<TrotroRoute> routes) {
  final byId = <String, Stop>{};
  for (final r in routes) {
    for (final s in r.stops) {
      byId.putIfAbsent(s.id, () => s);
    }
  }
  return byId.values.toList()
    ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
}

final _cedis = NumberFormat.currency(symbol: 'GH₵ ', decimalDigits: 2);

/// 750 → "GH₵ 7.50".
String formatPesewas(int pesewas) => _cedis.format(pesewas / 100);
