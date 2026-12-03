import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';
import '../data/route_repository.dart';
import '../models/trotro_route.dart';

final routeRepositoryProvider = Provider<RouteRepository>(
  (ref) => RouteRepository(
    client: supabaseConfigured ? Supabase.instance.client : null,
  ),
);

/// The routes to show, and where they came from. Refresh with
/// `ref.invalidate(routesProvider)`.
final routesProvider = FutureProvider<RoutesSnapshot>(
  (ref) => ref.watch(routeRepositoryProvider).load(),
);

/// The route the user has picked on the map, or null when none is.
final selectedRouteIdProvider =
    NotifierProvider<SelectedRouteNotifier, String?>(SelectedRouteNotifier.new);

class SelectedRouteNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? routeId) => state = routeId;
}

/// The selected route itself, or null (also when it is no longer in the
/// loaded routes).
final selectedRouteProvider = Provider<TrotroRoute?>((ref) {
  final id = ref.watch(selectedRouteIdProvider);
  if (id == null) return null;
  final routes = ref.watch(routesProvider).value?.routes ?? const [];
  for (final r in routes) {
    if (r.id == id) return r;
  }
  return null;
});
