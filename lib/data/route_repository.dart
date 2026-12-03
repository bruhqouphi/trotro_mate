import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/trotro_route.dart';
import 'route_cache.dart';
import 'sample_routes.dart';
import 'supabase_routes.dart';

/// Where the routes on screen came from.
enum RouteSource {
  /// Downloaded from Supabase just now.
  live,

  /// Download failed; these were saved on the phone at [RoutesSnapshot.savedAt].
  cached,

  /// Supabase isn't configured; built-in placeholder routes.
  sample,
}

class RoutesSnapshot {
  const RoutesSnapshot(this.routes, this.source, {this.savedAt});

  final List<TrotroRoute> routes;
  final RouteSource source;
  final DateTime? savedAt;
}

class RouteRepository {
  /// With no [client], [load] returns the sample routes.
  RouteRepository({this.client, RouteCache? cache})
    : cache = cache ?? RouteCache();

  final SupabaseClient? client;
  final RouteCache cache;

  static const _timeout = Duration(seconds: 15);

  /// Downloads the routes and saves them on the phone. If the download
  /// fails, returns the saved copy instead; if there is none, throws.
  Future<RoutesSnapshot> load() async {
    final client = this.client;
    if (client == null) {
      return const RoutesSnapshot(sampleRoutes, RouteSource.sample);
    }

    try {
      final rows = await client
          .from('routes')
          .select(supabaseRoutesSelect)
          .order('name', ascending: true)
          .timeout(_timeout);
      final routes = parseSupabaseRoutes(rows);
      try {
        await cache.save(routes);
      } catch (e) {
        debugPrint('Could not save routes for offline use: $e');
      }
      return RoutesSnapshot(routes, RouteSource.live);
    } catch (e) {
      debugPrint('Could not download routes: $e');
      final saved = await cache.read().catchError((_) => null);
      if (saved == null) rethrow;
      final (routes, savedAt) = saved;
      return RoutesSnapshot(routes, RouteSource.cached, savedAt: savedAt);
    }
  }
}
