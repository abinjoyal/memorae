import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:memorae/core/constants/storage_constants.dart';
import 'package:memorae/core/database/daos/documents_dao.dart';
import 'package:memorae/core/database/daos/folders_dao.dart';
import 'package:memorae/core/database/daos/reminders_dao.dart';
import 'package:memorae/core/database/tables/documents_table.dart';
import 'package:memorae/core/database/tables/folders_table.dart';
import 'package:memorae/core/database/tables/reminders_table.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// Central Drift SQLite database configuration for MEMORAE.
@DriftDatabase(
  tables: [Folders, Documents, Reminders],
  daos: [FoldersDao, DocumentsDao, RemindersDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => StorageConstants.databaseVersion;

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
