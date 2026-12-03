import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/route_repository.dart';
import '../fares/fare_lookup.dart';
import '../models/trotro_route.dart';
import '../state/navigation.dart';
import '../state/route_providers.dart';

/// Pick where you're boarding and where you're going; see which trotros run
/// between them and what each costs.
class FareLookupScreen extends ConsumerStatefulWidget {
  const FareLookupScreen({super.key});

  @override
  ConsumerState<FareLookupScreen> createState() => _FareLookupScreenState();
}

class _FareLookupScreenState extends ConsumerState<FareLookupScreen> {
  String? _fromId;
  String? _toId;

  // Rebuilt with a new key on swap so the menus show the swapped text.
  int _pickerGeneration = 0;

  void _swap() => setState(() {
    final from = _fromId;
    _fromId = _toId;
    _toId = from;
    _pickerGeneration++;
  });

  void _showOnMap(String routeId) {
    ref.read(selectedRouteIdProvider.notifier).select(routeId);
    ref.read(homeTabProvider.notifier).show(HomeTab.map);
  }

  @override
  Widget build(BuildContext context) {
    final routesAsync = ref.watch(routesProvider);
    final snapshot = routesAsync.value;

    return Scaffold(
      appBar: AppBar(title: const Text('Fares')),
      body: switch (snapshot) {
        null when routesAsync.hasError => _Centered(
          "Couldn't load routes. Check your connection and try again.",
          action: TextButton(
            onPressed: () => ref.invalidate(routesProvider),
            child: const Text('Try again'),
          ),
        ),
        null => const _Centered('Loading routes…', loading: true),
        _ => _buildLookup(context, snapshot),
      },
    );
  }

  Widget _buildLookup(BuildContext context, RoutesSnapshot snapshot) {
    final stops = allStops(snapshot.routes);
    final ids = {for (final s in stops) s.id};
    // A refresh can remove a chosen stop.
    final fromId = ids.contains(_fromId) ? _fromId : null;
    final toId = ids.contains(_toId) ? _toId : null;

    final theme = Theme.of(context);
    final notice = switch (snapshot.source) {
      RouteSource.live => null,
      RouteSource.sample => 'Sample fares – made up, not real prices',
      RouteSource.cached =>
        'Offline – fares saved ${snapshot.savedAt == null ? 'earlier' : DateFormat('d MMM, HH:mm').format(snapshot.savedAt!)}',
    };

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (notice != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              notice,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: Column(
                key: ValueKey(_pickerGeneration),
                children: [
                  _StopPicker(
                    label: 'From',
                    icon: Icons.trip_origin,
                    stops: stops,
                    selectedId: fromId,
                    onSelected: (id) => setState(() => _fromId = id),
                  ),
                  const SizedBox(height: 12),
                  _StopPicker(
                    label: 'To',
                    icon: Icons.place,
                    stops: stops,
                    selectedId: toId,
                    onSelected: (id) => setState(() => _toId = id),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Swap',
              icon: const Icon(Icons.swap_vert),
              onPressed: fromId == null && toId == null ? null : _swap,
            ),
          ],
        ),
        const SizedBox(height: 24),
        ..._results(context, snapshot.routes, fromId, toId),
      ],
    );
  }

  List<Widget> _results(
    BuildContext context,
    List<TrotroRoute> routes,
    String? fromId,
    String? toId,
  ) {
    if (fromId == null || toId == null) {
      return const [_Hint('Choose where you board and where you are going.')];
    }
    if (fromId == toId) {
      return const [_Hint('Pick two different stops.')];
    }
    final options = findFares(routes, fromId, toId);
    if (options.isEmpty) {
      return const [
        _Hint(
          'No single trotro runs between these stops. '
          'You may need to change at a station on the way.',
        ),
      ];
    }
    return [
      Text(
        options.length == 1 ? '1 trotro' : '${options.length} trotros',
        style: Theme.of(context).textTheme.titleSmall,
      ),
      const SizedBox(height: 8),
      for (final o in options)
        _FareCard(option: o, onShowOnMap: () => _showOnMap(o.route.id)),
    ];
  }
}

class _StopPicker extends StatelessWidget {
  const _StopPicker({
    required this.label,
    required this.icon,
    required this.stops,
    required this.selectedId,
    required this.onSelected,
  });

  final String label;
  final IconData icon;
  final List<Stop> stops;
  final String? selectedId;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return DropdownMenu<String>(
      label: Text(label),
      leadingIcon: Icon(icon),
      initialSelection: selectedId,
      enableFilter: true,
      requestFocusOnTap: true,
      expandedInsets: EdgeInsets.zero,
      menuHeight: 320,
      onSelected: onSelected,
      dropdownMenuEntries: [
        for (final s in stops) DropdownMenuEntry(value: s.id, label: s.name),
      ],
    );
  }
}

class _FareCard extends StatelessWidget {
  const _FareCard({required this.option, required this.onShowOnMap});

  final FareOption option;
  final VoidCallback onShowOnMap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final route = option.route;
    final fare = option.fare;
    final color = Color(
      int.parse(route.colorHex.substring(1), radix: 16) | 0xFF000000,
    );
    final stops = option.stopCount == 1
        ? '1 stop'
        : '${option.stopCount} stops';
    final since = fare?.effectiveFrom == null
        ? null
        : 'since ${DateFormat('d MMM y').format(fare!.effectiveFrom!)}';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onShowOnMap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 6,
                height: 48,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(route.name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      [stops, ?since].join(' · '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Show on map',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              fare == null
                  ? Text(
                      'Fare not\nrecorded',
                      textAlign: TextAlign.end,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    )
                  : Text(
                      formatPesewas(fare.pesewas),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered(this.text, {this.action, this.loading = false});

  final String text;
  final Widget? action;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (loading) const CircularProgressIndicator(),
            if (loading) const SizedBox(height: 16),
            Text(text, textAlign: TextAlign.center),
            ?action,
          ],
        ),
      ),
    );
  }
}
