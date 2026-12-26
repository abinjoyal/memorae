import 'package:drift/drift.dart';
import 'package:memorae/core/database/app_database.dart';
import 'package:memorae/core/database/tables/reminders_table.dart';

part 'reminders_dao.g.dart';

/// Data Access Object for document expiry reminder schedules.
@DriftAccessor(tables: [Reminders])
class RemindersDao extends DatabaseAccessor<AppDatabase>
    with _$RemindersDaoMixin {
  RemindersDao(super.attachedDatabase);

  Stream<List<Reminder>> watchRemindersForDocument(String documentId) {
    return (select(reminders)
          ..where((t) => t.documentId.equals(documentId))
          ..orderBy([(t) => OrderingTerm.asc(t.scheduledAt)]))
        .watch();
  }

  Stream<List<Reminder>> watchEnabledReminders() {
    return (select(reminders)
          ..where((t) => t.isEnabled.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.scheduledAt)]))
        .watch();
  }

  Future<int> insertReminder(RemindersCompanion entry) {
    return into(reminders).insert(entry);
  }

  Future<int> toggleReminder(String id, bool isEnabled) {
    return (update(reminders)..where((t) => t.id.equals(id))).write(
      RemindersCompanion(isEnabled: Value(isEnabled)),
    );
  }

  Future<int> deleteRemindersForDocument(String documentId) {
    return (delete(reminders)..where((t) => t.documentId.equals(documentId)))
        .go();
  }
}
