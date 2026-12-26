import 'package:drift/drift.dart';

/// Drift table definition for user-created document folders.
class Folders extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 50)();
  TextColumn get iconKey => text().withDefault(const Constant('folder'))();
  IntColumn get colorValue => integer().withDefault(const Constant(0xFF356B4A))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
