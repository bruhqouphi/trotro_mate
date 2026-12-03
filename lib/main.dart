import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/route_map_screen.dart';

void main() {
  runApp(const ProviderScope(child: TrotroMateApp()));
}

class TrotroMateApp extends StatelessWidget {
  const TrotroMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Trotro Mate',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.orange)),
      home: const RouteMapScreen(),
    );
  }
}
