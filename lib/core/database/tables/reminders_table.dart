import 'package:drift/drift.dart';
import 'package:memorae/core/database/tables/documents_table.dart';

/// Drift table definition for scheduled document expiry reminders.
class Reminders extends Table {
  TextColumn get id => text()();
  TextColumn get documentId => text().references(
        Documents,
        #id,
        onDelete: KeyAction.cascade,
      )();
  IntColumn get daysBefore => integer().withDefault(const Constant(7))();
  DateTimeColumn get scheduledAt => dateTime()();
  IntColumn get notificationId => integer()();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
