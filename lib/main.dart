import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config.dart';
import 'screens/route_map_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (supabaseConfigured) {
    await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabasePublishableKey,
    );
  }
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
