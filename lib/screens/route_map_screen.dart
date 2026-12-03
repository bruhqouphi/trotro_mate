import 'dart:math' show Point;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

import '../map/route_geojson.dart';
import '../models/trotro_route.dart';
import '../state/route_providers.dart';

/// Central Kumasi, where the sample routes are.
const _initialCamera = CameraPosition(
  target: LatLng(6.6885, -1.6244),
  zoom: 12.5,
);

const _routesSource = 'routes';
const _stopsSource = 'stops';
const _routesLayer = 'routes-line';
const _stopsLayer = 'stops-circle';

class RouteMapScreen extends ConsumerStatefulWidget {
  const RouteMapScreen({super.key});

  @override
  ConsumerState<RouteMapScreen> createState() => _RouteMapScreenState();
}

class _RouteMapScreenState extends ConsumerState<RouteMapScreen> {
  MapLibreMapController? _map;
  bool _styleReady = false;
  bool _showMyLocation = false;
  bool _locating = false;

  void _onMapCreated(MapLibreMapController controller) {
    _map = controller;
    controller.onFeatureTapped.add(_onFeatureTapped);
  }

  @override
  void dispose() {
    _map?.onFeatureTapped.remove(_onFeatureTapped);
    super.dispose();
  }

  Future<void> _onStyleLoaded() async {
    final map = _map;
    if (map == null) return;
    final routes = ref.read(routesProvider);
    final selected = ref.read(selectedRouteIdProvider);

    await map.addGeoJsonSource(_routesSource, routesToGeoJson(routes));
    await map.addGeoJsonSource(_stopsSource, stopsToGeoJson(routes));
    await map.addLineLayer(_routesSource, _routesLayer, _lineStyle(selected));
    await map.addCircleLayer(_stopsSource, _stopsLayer, _stopStyle(selected));
    _styleReady = true;
  }

  void _onFeatureTapped(
    Point<double> point,
    LatLng coordinates,
    String id,
    String layerId,
    Annotation? annotation,
  ) {
    final routeId = routeIdFromFeatureId(id);
    if (routeId != null) {
      ref.read(selectedRouteIdProvider.notifier).select(routeId);
    }
  }

  /// Restyles the layers and moves the camera when the selection changes.
  Future<void> _applySelection(String? routeId) async {
    final map = _map;
    if (map == null || !_styleReady) return;
    await map.setLayerProperties(_routesLayer, _lineStyle(routeId));
    await map.setLayerProperties(_stopsLayer, _stopStyle(routeId));

    final route = ref.read(selectedRouteProvider);
    if (route != null) await _fitRoute(route);
  }

  Future<void> _fitRoute(TrotroRoute route) async {
    final (minLat, minLng, maxLat, maxLng) = routeBounds(route);
    final panelHeight = MediaQuery.sizeOf(context).height * 0.4;
    await _map?.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        left: 48,
        right: 48,
        top: 48,
        bottom: panelHeight + 24,
      ),
    );
  }

  Future<void> _goToStop(Stop stop) async {
    await _map?.animateCamera(
      CameraUpdate.newLatLngZoom(LatLng(stop.lat, stop.lng), 16),
    );
  }

  Future<void> _goToMyLocation() async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _toast('Turn on location to see where you are.');
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _toast('Location permission is needed to show where you are.');
        return;
      }
      if (!mounted) return;
      setState(() => _showMyLocation = true);
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      await _map?.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(pos.latitude, pos.longitude), 15),
      );
    } catch (_) {
      _toast("Couldn't get your location. Try again.");
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(selectedRouteIdProvider, (_, next) => _applySelection(next));
    final routes = ref.watch(routesProvider);
    final selected = ref.watch(selectedRouteProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Trotro Mate')),
      body: Stack(
        children: [
          MapLibreMap(
            styleString: MapLibreStyles.openfreemapLiberty,
            initialCameraPosition: _initialCamera,
            onMapCreated: _onMapCreated,
            onStyleLoadedCallback: _onStyleLoaded,
            myLocationEnabled: _showMyLocation,
            attributionButtonPosition: AttributionButtonPosition.topLeft,
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 16, bottom: 12),
                  child: FloatingActionButton.small(
                    heroTag: 'my-location',
                    tooltip: 'My location',
                    onPressed: _goToMyLocation,
                    child: _locating
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.my_location),
                  ),
                ),
                _BottomPanel(
                  routes: routes,
                  selected: selected,
                  onSelect: (id) =>
                      ref.read(selectedRouteIdProvider.notifier).select(id),
                  onStopTap: _goToStop,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Line style: every route in its colour; once one is selected, it is drawn
/// thicker and the others fade.
LineLayerProperties _lineStyle(String? selectedId) {
  final isSelected = ['==', ['get', 'route_id'], selectedId ?? ''];
  return LineLayerProperties(
    lineColor: ['get', 'color'],
    lineJoin: 'round',
    lineCap: 'round',
    lineWidth: selectedId == null ? 5.0 : ['case', isSelected, 7.0, 3.0],
    lineOpacity: selectedId == null ? 0.9 : ['case', isSelected, 1.0, 0.25],
  );
}

/// Stop style: white dots ringed in the route colour; terminals are larger.
CircleLayerProperties _stopStyle(String? selectedId) {
  final isSelected = ['==', ['get', 'route_id'], selectedId ?? ''];
  final opacity = selectedId == null ? 1.0 : ['case', isSelected, 1.0, 0.2];
  return CircleLayerProperties(
    circleColor: '#FFFFFF',
    circleRadius: ['case', ['get', 'terminal'], 7.0, 5.0],
    circleStrokeColor: ['get', 'color'],
    circleStrokeWidth: 3.0,
    circleOpacity: opacity,
    circleStrokeOpacity: opacity,
  );
}

Color _parseHex(String hex) =>
    Color(int.parse(hex.replaceFirst('#', ''), radix: 16) | 0xFF000000);

class _BottomPanel extends StatelessWidget {
  const _BottomPanel({
    required this.routes,
    required this.selected,
    required this.onSelect,
    required this.onStopTap,
  });

  final List<TrotroRoute> routes;
  final TrotroRoute? selected;
  final ValueChanged<String?> onSelect;
  final ValueChanged<Stop> onStopTap;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.4;
    final route = selected;
    return Material(
      elevation: 8,
      color: Theme.of(context).colorScheme.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: route == null
              ? _RouteList(routes: routes, onSelect: onSelect)
              : _RouteDetail(
                  route: route,
                  onBack: () => onSelect(null),
                  onStopTap: onStopTap,
                ),
        ),
      ),
    );
  }
}

class _RouteList extends StatelessWidget {
  const _RouteList({required this.routes, required this.onSelect});

  final List<TrotroRoute> routes;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Text(
            'Routes',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        for (final r in routes)
          ListTile(
            leading: CircleAvatar(
              radius: 8,
              backgroundColor: _parseHex(r.colorHex),
            ),
            title: Text(r.name),
            subtitle: Text('${r.stops.length} stops'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => onSelect(r.id),
          ),
      ],
    );
  }
}

class _RouteDetail extends StatelessWidget {
  const _RouteDetail({
    required this.route,
    required this.onBack,
    required this.onStopTap,
  });

  final TrotroRoute route;
  final VoidCallback onBack;
  final ValueChanged<Stop> onStopTap;

  @override
  Widget build(BuildContext context) {
    final color = _parseHex(route.colorHex);
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 16, 0),
          child: Row(
            children: [
              IconButton(
                tooltip: 'All routes',
                icon: const Icon(Icons.arrow_back),
                onPressed: onBack,
              ),
              Expanded(child: Text(route.name, style: textTheme.titleMedium)),
            ],
          ),
        ),
        Flexible(
          child: ListView.builder(
            shrinkWrap: true,
            padding: const EdgeInsets.only(bottom: 12),
            itemCount: route.stops.length,
            itemBuilder: (context, i) => _StopRow(
              stop: route.stops[i],
              color: color,
              isFirst: i == 0,
              isLast: i == route.stops.length - 1,
              onTap: () => onStopTap(route.stops[i]),
            ),
          ),
        ),
      ],
    );
  }
}

/// One stop in the route timeline: a dot on a vertical line in the route
/// colour, then the stop name.
class _StopRow extends StatelessWidget {
  const _StopRow({
    required this.stop,
    required this.color,
    required this.isFirst,
    required this.isLast,
    required this.onTap,
  });

  final Stop stop;
  final Color color;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final terminal = isFirst || isLast;
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            SizedBox(
              width: 56,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Column(
                    children: [
                      Expanded(
                        child: Container(
                          width: 4,
                          color: isFirst ? Colors.transparent : color,
                        ),
                      ),
                      Expanded(
                        child: Container(
                          width: 4,
                          color: isLast ? Colors.transparent : color,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: terminal ? 16 : 12,
                    height: terminal ? 16 : 12,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: color, width: 3),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Text(
                stop.name,
                style: terminal
                    ? const TextStyle(fontWeight: FontWeight.w600)
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
