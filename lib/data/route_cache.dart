import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../models/trotro_route.dart';

/// Routes saved on the phone after the last successful download, so the map
/// still works without a connection.
class RouteCache {
  Database? _db;

  Future<Database> _open() async => _db ??= await openDatabase(
    '${await getDatabasesPath()}/trotro_mate.db',
    version: 1,
    onCreate: (db, _) => db.execute(
      // A single row holding the whole route list as JSON.
      'CREATE TABLE route_cache ('
      ' id INTEGER PRIMARY KEY CHECK (id = 1),'
      ' json TEXT NOT NULL,'
      ' saved_at INTEGER NOT NULL)',
    ),
  );

  Future<void> save(List<TrotroRoute> routes) async {
    final db = await _open();
    await db.insert('route_cache', {
      'id': 1,
      'json': jsonEncode([for (final r in routes) r.toJson()]),
      'saved_at': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// The saved routes and when they were saved, or null if nothing is saved.
  Future<(List<TrotroRoute>, DateTime)?> read() async {
    final db = await _open();
    final rows = await db.query('route_cache', where: 'id = 1');
    if (rows.isEmpty) return null;
    final list = jsonDecode(rows.first['json'] as String) as List;
    return (
      [
        for (final r in list)
          TrotroRoute.fromJson((r as Map).cast<String, dynamic>()),
      ],
      DateTime.fromMillisecondsSinceEpoch(rows.first['saved_at'] as int),
    );
  }
}
