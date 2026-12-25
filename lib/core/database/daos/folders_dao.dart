import 'package:drift/drift.dart';
import 'package:memorae/core/database/app_database.dart';
import 'package:memorae/core/database/tables/documents_table.dart';
import 'package:memorae/core/database/tables/folders_table.dart';

part 'folders_dao.g.dart';

/// Data Access Object for folder CRUD operations and document counts.
@DriftAccessor(tables: [Folders, Documents])
class FoldersDao extends DatabaseAccessor<AppDatabase> with _$FoldersDaoMixin {
  FoldersDao(super.attachedDatabase);

  Stream<List<Folder>> watchAllFolders() {
    return (select(folders)
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  Future<Folder?> getFolderById(String id) {
    return (select(folders)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<int> insertFolder(FoldersCompanion entry) {
    return into(folders).insert(entry);
  }

  Future<bool> updateFolder(FoldersCompanion entry) {
    return update(folders).replace(entry);
  }

  Future<int> deleteFolder(String id) {
    return (delete(folders)..where((t) => t.id.equals(id))).go();
  }

  Stream<int> watchDocumentCount(String folderId) {
    final countExp = documents.id.count();
    final query = selectOnly(documents)
      ..addColumns([countExp])
      ..where(documents.folderId.equals(folderId));
    return query.watchSingle().map((row) => row.read(countExp) ?? 0);
  }
}
