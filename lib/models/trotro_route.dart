/// A stop where a trotro picks up or drops off passengers.
class Stop {
  const Stop({required this.name, required this.lat, required this.lng});

  final String name;
  final double lat;
  final double lng;
}

/// A trotro route: an ordered list of stops from one terminal to another.
class TrotroRoute {
  const TrotroRoute({
    required this.id,
    required this.name,
    required this.colorHex,
    required this.stops,
  });

  final String id;
  final String name;

  /// Line colour on the map, as `#RRGGBB`.
  final String colorHex;

  /// Stops in travel order, at least two. The first and last are the
  /// terminals.
  final List<Stop> stops;

  Stop get origin => stops.first;
  Stop get destination => stops.last;
}
