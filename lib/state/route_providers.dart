import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/sample_routes.dart';
import '../models/trotro_route.dart';

/// All known routes. Sample data for now; swap for a Supabase/sqflite-backed
/// provider later without touching the map screen.
final routesProvider = Provider<List<TrotroRoute>>((ref) => sampleRoutes);

/// The route the user has picked on the map, or null when none is.
final selectedRouteIdProvider =
    NotifierProvider<SelectedRouteNotifier, String?>(SelectedRouteNotifier.new);

class SelectedRouteNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? routeId) => state = routeId;
}

/// The selected route itself, or null.
final selectedRouteProvider = Provider<TrotroRoute?>((ref) {
  final id = ref.watch(selectedRouteIdProvider);
  if (id == null) return null;
  for (final r in ref.watch(routesProvider)) {
    if (r.id == id) return r;
  }
  return null;
});
