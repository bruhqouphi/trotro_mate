import '../models/trotro_route.dart';

/// GeoJSON for the route lines. Each feature carries a top-level `id` (Android
/// and iOS need one for taps) plus `route_id` and `color` properties.
Map<String, dynamic> routesToGeoJson(List<TrotroRoute> routes) => {
  'type': 'FeatureCollection',
  'features': [
    for (final route in routes)
      {
        'type': 'Feature',
        'id': routeFeatureId(route.id),
        'properties': {'route_id': route.id, 'color': route.colorHex},
        'geometry': {
          'type': 'LineString',
          // GeoJSON order is [longitude, latitude].
          'coordinates': [
            for (final s in route.stops) [s.lng, s.lat],
          ],
        },
      },
  ],
};

/// GeoJSON for the stops: one point per stop per route, so a stop shared by
/// two routes appears for each of them.
Map<String, dynamic> stopsToGeoJson(List<TrotroRoute> routes) => {
  'type': 'FeatureCollection',
  'features': [
    for (final route in routes)
      for (var i = 0; i < route.stops.length; i++)
        {
          'type': 'Feature',
          'id': stopFeatureId(route.id, i),
          'properties': {
            'route_id': route.id,
            'color': route.colorHex,
            'name': route.stops[i].name,
            'terminal': i == 0 || i == route.stops.length - 1,
          },
          'geometry': {
            'type': 'Point',
            'coordinates': [route.stops[i].lng, route.stops[i].lat],
          },
        },
  ],
};

String routeFeatureId(String routeId) => 'route:$routeId';
String stopFeatureId(String routeId, int index) => 'stop:$routeId:$index';

/// The route id inside a feature id made by [routeFeatureId] or
/// [stopFeatureId], or null for any other id.
String? routeIdFromFeatureId(String featureId) {
  final parts = featureId.split(':');
  if (parts.length < 2 || (parts[0] != 'route' && parts[0] != 'stop')) {
    return null;
  }
  return parts[1];
}

/// South-west and north-east corners `(minLat, minLng, maxLat, maxLng)` of a
/// route's stops.
(double, double, double, double) routeBounds(TrotroRoute route) {
  var minLat = route.stops.first.lat, maxLat = minLat;
  var minLng = route.stops.first.lng, maxLng = minLng;
  for (final s in route.stops) {
    if (s.lat < minLat) minLat = s.lat;
    if (s.lat > maxLat) maxLat = s.lat;
    if (s.lng < minLng) minLng = s.lng;
    if (s.lng > maxLng) maxLng = s.lng;
  }
  return (minLat, minLng, maxLat, maxLng);
}
