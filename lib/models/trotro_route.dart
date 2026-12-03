/// A stop where a trotro picks up or drops off passengers.
class Stop {
  const Stop({required this.name, required this.lat, required this.lng});

  final String name;
  final double lat;
  final double lng;

  factory Stop.fromJson(Map<String, dynamic> json) => Stop(
    name: json['name'] as String,
    lat: (json['lat'] as num).toDouble(),
    lng: (json['lng'] as num).toDouble(),
  );

  Map<String, dynamic> toJson() => {'name': name, 'lat': lat, 'lng': lng};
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

  factory TrotroRoute.fromJson(Map<String, dynamic> json) => TrotroRoute(
    id: json['id'] as String,
    name: json['name'] as String,
    colorHex: json['colorHex'] as String,
    stops: [
      for (final s in json['stops'] as List)
        Stop.fromJson((s as Map).cast<String, dynamic>()),
    ],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'colorHex': colorHex,
    'stops': [for (final s in stops) s.toJson()],
  };
}
