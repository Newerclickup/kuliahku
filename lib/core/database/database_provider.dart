import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/core/database/app_database.dart';

/// Provider tunggal untuk instance `AppDatabase`.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
