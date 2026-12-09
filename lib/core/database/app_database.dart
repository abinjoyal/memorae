import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:memorae/core/constants/storage_constants.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Central Drift SQLite database configuration for MEMORAE.
///
/// When feature tables and DAOs are added under `tables/` and `daos/`,
/// annotate this class with `@DriftDatabase(tables: [...], daos: [...])`
/// and run `dart run build_runner build` to generate `_$AppDatabase`.
class AppDatabase extends GeneratedDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => StorageConstants.databaseVersion;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          // Handle incremental schema migrations here as databaseVersion grows.
        },
        beforeOpen: (OpeningDetails details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, StorageConstants.databaseName));
    return NativeDatabase.createInBackground(file);
  });
}

