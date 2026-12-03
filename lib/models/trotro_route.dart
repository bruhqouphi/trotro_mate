/// A stop where a trotro picks up or drops off passengers.
class Stop {
  const Stop({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
  });

  /// Same id on every route that uses this stop.
  final String id;
  final String name;
  final double lat;
  final double lng;

  factory Stop.fromJson(Map<String, dynamic> json) => Stop(
    // Older saved copies had no id; the name stood in for one.
    id: (json['id'] ?? json['name']) as String,
    name: json['name'] as String,
    lat: (json['lat'] as num).toDouble(),
    lng: (json['lng'] as num).toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'lat': lat,
    'lng': lng,
  };
}

/// The fare for riding a route between two of its stops. The same fare
/// applies in both directions.
class Fare {
  const Fare({
    required this.fromIndex,
    required this.toIndex,
    required this.pesewas,
    this.effectiveFrom,
  });

  /// Indexes into [TrotroRoute.stops], with [fromIndex] < [toIndex].
  final int fromIndex;
  final int toIndex;

  /// The fare in pesewas (GH₵ 1 = 100 pesewas).
  final int pesewas;

  /// The date this fare took effect, if known.
  final DateTime? effectiveFrom;

  factory Fare.fromJson(Map<String, dynamic> json) => Fare(
    fromIndex: json['fromIndex'] as int,
    toIndex: json['toIndex'] as int,
    pesewas: json['pesewas'] as int,
    effectiveFrom: json['effectiveFrom'] == null
        ? null
        : DateTime.parse(json['effectiveFrom'] as String),
  );

  Map<String, dynamic> toJson() => {
    'fromIndex': fromIndex,
    'toIndex': toIndex,
    'pesewas': pesewas,
    'effectiveFrom': effectiveFrom?.toIso8601String(),
  };
}

/// A trotro route: an ordered list of stops from one terminal to another.
class TrotroRoute {
  const TrotroRoute({
    required this.id,
    required this.name,
    required this.colorHex,
    required this.stops,
    this.fares = const [],
  });

  final String id;
  final String name;

  /// Line colour on the map, as `#RRGGBB`.
  final String colorHex;

  /// Stops in travel order, at least two. The first and last are the
  /// terminals.
  final List<Stop> stops;

  /// Recorded fares. Pairs of stops with no entry have no known fare.
  final List<Fare> fares;

  Stop get origin => stops.first;
  Stop get destination => stops.last;

  /// The fare between the stops at indexes [a] and [b], in either order, or
  /// null if none is recorded.
  Fare? fareBetween(int a, int b) {
    final (lo, hi) = a < b ? (a, b) : (b, a);
    for (final f in fares) {
      if (f.fromIndex == lo && f.toIndex == hi) return f;
    }
    return null;
  }

  factory TrotroRoute.fromJson(Map<String, dynamic> json) => TrotroRoute(
    id: json['id'] as String,
    name: json['name'] as String,
    colorHex: json['colorHex'] as String,
    stops: [
      for (final s in json['stops'] as List)
        Stop.fromJson((s as Map).cast<String, dynamic>()),
    ],
    fares: [
      for (final f in (json['fares'] as List? ?? const []))
        Fare.fromJson((f as Map).cast<String, dynamic>()),
    ],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'colorHex': colorHex,
    'stops': [for (final s in stops) s.toJson()],
    'fares': [for (final f in fares) f.toJson()],
  };
}
