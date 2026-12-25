import 'package:drift/drift.dart';
import 'package:memorae/core/database/app_database.dart';
import 'package:memorae/core/database/tables/documents_table.dart';

part 'documents_dao.g.dart';

/// Data Access Object for document metadata CRUD operations.
@DriftAccessor(tables: [Documents])
class DocumentsDao extends DatabaseAccessor<AppDatabase>
    with _$DocumentsDaoMixin {
  DocumentsDao(super.attachedDatabase);

  Stream<List<Document>> watchDocumentsInFolder(String folderId) {
    return (select(documents)
          ..where((t) => t.folderId.equals(folderId))
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  Stream<List<Document>> watchAllDocuments() {
    return (select(documents)
          ..orderBy([(t) => OrderingTerm.asc(t.expiryDate)]))
        .watch();
  }

  Future<Document?> getDocumentById(String id) {
    return (select(documents)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<int> insertDocument(DocumentsCompanion entry) {
    return into(documents).insert(entry);
  }

  Future<bool> updateDocument(DocumentsCompanion entry) {
    return update(documents).replace(entry);
  }

  Future<int> deleteDocument(String id) {
    return (delete(documents)..where((t) => t.id.equals(id))).go();
  }
}
