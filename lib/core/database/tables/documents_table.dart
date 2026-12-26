import 'package:drift/drift.dart';
import 'package:memorae/core/database/tables/folders_table.dart';

/// Drift table definition for stored personal document metadata.
class Documents extends Table {
  TextColumn get id => text()();
  TextColumn get folderId => text().references(
        Folders,
        #id,
        onDelete: KeyAction.cascade,
      )();
  TextColumn get title => text().withLength(min: 1, max: 100)();
  TextColumn get filePath => text()();
  TextColumn get fileType => text()();
  IntColumn get fileSizeBytes => integer().withDefault(const Constant(0))();
  DateTimeColumn get issueDate => dateTime().nullable()();
  DateTimeColumn get expiryDate => dateTime().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
