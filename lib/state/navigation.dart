import 'package:flutter_riverpod/flutter_riverpod.dart';

enum HomeTab { map, fares }

/// The bottom-bar tab on show.
final homeTabProvider = NotifierProvider<HomeTabNotifier, HomeTab>(
  HomeTabNotifier.new,
);

class HomeTabNotifier extends Notifier<HomeTab> {
  @override
  HomeTab build() => HomeTab.map;

  void show(HomeTab tab) => state = tab;
}
