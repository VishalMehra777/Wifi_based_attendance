import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'connection/unsupported.dart'
    if (dart.library.ffi) 'connection/native.dart'
    if (dart.library.html) 'connection/web.dart';

part 'attendance_database.g.dart';

class AttendanceIssues extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get timestamp => dateTime()();
  TextColumn get label => text()(); // Late / Early
  TextColumn get comment => text().nullable()(); // Added for Admin comments
}

@DriftDatabase(tables: [AttendanceIssues])
class AttendanceDatabase extends _$AttendanceDatabase {
  AttendanceDatabase() : super(connect());

  @override
  int get schemaVersion => 2; // Bumped version

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          // We added the comment column in v2
          await m.addColumn(attendanceIssues, attendanceIssues.comment);
        }
      },
    );
  }

  Future<void> addIssue(String label, {String? comment}) async {
    await into(attendanceIssues).insert(
      AttendanceIssuesCompanion.insert(
        timestamp: DateTime.now(),
        label: label,
        comment: comment != null ? Value(comment) : const Value.absent(),
      ),
    );
  }

  Future<void> addDailyActivity(String label, String activity) async {
    await into(attendanceIssues).insert(
      AttendanceIssuesCompanion.insert(
        timestamp: DateTime.now(),
        label: label,
        comment: Value(activity),
      ),
    );
  }

  Future<void> updateIssueComment(int id, String newComment) async {
    await (update(attendanceIssues)..where((t) => t.id.equals(id))).write(
      AttendanceIssuesCompanion(comment: Value(newComment)),
    );
  }

  Future<List<AttendanceIssue>> getCurrentMonthIssues() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 1);

    return (select(attendanceIssues)..where(
          (tbl) =>
              tbl.timestamp.isBetween(Variable(start), Variable(end)) &
              tbl.label.isNotIn(["DAILY_PLAN", "DAILY_ACHIEVEMENT"]),
        ))
        .get();
  }

  Future<List<AttendanceIssue>> getDailyActivities() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 1);

    return (select(attendanceIssues)..where(
          (tbl) =>
              tbl.timestamp.isBetween(Variable(start), Variable(end)) &
              tbl.label.isIn(["DAILY_PLAN", "DAILY_ACHIEVEMENT"]),
        ))
        .get();
  }

  // Get all current month data including attendance issues and daily tasks
  Future<List<AttendanceIssue>> getAllCurrentMonthData() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 1);

    return (select(attendanceIssues)
          ..where(
            (tbl) => tbl.timestamp.isBetween(Variable(start), Variable(end)),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.timestamp)]))
        .get();
  }

  // New: Sync absent records for past days
  Future<void> syncAbsentRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final regDateStr = prefs.getString('registration_date');
    if (regDateStr == null) return; // Cannot sync without registration date

    final registrationDate = DateTime.parse(regDateStr);
    final now = DateTime.now();

    // Calculate sync start: max of (1st of current month, registration date)
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    DateTime syncStart;

    if (registrationDate.isAfter(firstDayOfMonth)) {
      syncStart = DateTime(
        registrationDate.year,
        registrationDate.month,
        registrationDate.day,
      );
    } else {
      syncStart = firstDayOfMonth;
    }

    // Iterate from syncStart to yesterday
    final difference = now.difference(syncStart).inDays;

    for (int i = 0; i < difference; i++) {
      final date = syncStart.add(Duration(days: i));

      // Skip Sundays
      if (date.weekday == DateTime.sunday) continue;

      final startOfDay = DateTime(date.year, date.month, date.day, 0, 0, 0);
      final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

      // Check if any record exists for this day
      final existing =
          await (select(attendanceIssues)
                ..where(
                  (tbl) => tbl.timestamp.isBetween(
                    Variable(startOfDay),
                    Variable(endOfDay),
                  ),
                )
                ..limit(1))
              .get();

      if (existing.isEmpty) {
        // Insert "Absent" record for the missing day
        await into(attendanceIssues).insert(
          AttendanceIssuesCompanion.insert(
            timestamp: DateTime(date.year, date.month, date.day, 10, 0, 0),
            label: 'Absent',
            comment: const Value('No record found'),
          ),
        );
      }
    }
  }

  // ── Monthly Data for Sync ───────────────────────────────────────────────

  Future<List<AttendanceIssue>> getDataByMonth(int year, int month) {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 1);

    return (select(attendanceIssues)
          ..where(
            (tbl) => tbl.timestamp.isBetween(Variable(start), Variable(end)),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.timestamp)]))
        .get();
  }

  Future<List<AttendanceIssue>> getAllData() {
    return (select(attendanceIssues)
          ..orderBy([(t) => OrderingTerm.asc(t.timestamp)]))
        .get();
  }

  Future<void> upsertIssues(List<AttendanceIssue> records) async {
    await transaction(() async {
      for (final r in records) {
        // Simple check: exists on same day with same label?
        final dayStart = DateTime(
          r.timestamp.year,
          r.timestamp.month,
          r.timestamp.day,
          0,
          0,
          0,
        );
        final dayEnd = DateTime(
          r.timestamp.year,
          r.timestamp.month,
          r.timestamp.day,
          23,
          59,
          59,
        );

        final existing = await (select(attendanceIssues)
              ..where(
                (tbl) =>
                    tbl.timestamp.isBetween(
                      Variable(dayStart),
                      Variable(dayEnd),
                    ) &
                    tbl.label.equals(r.label),
              )
              ..limit(1))
            .get();

        if (existing.isEmpty) {
          await into(attendanceIssues).insert(
            AttendanceIssuesCompanion.insert(
              timestamp: r.timestamp,
              label: r.label,
              comment: r.comment != null ? Value(r.comment) : const Value.absent(),
            ),
          );
        } else {
          // Update comment if different
          if (r.comment != existing.first.comment) {
            await (update(attendanceIssues)
                  ..where((t) => t.id.equals(existing.first.id)))
                .write(AttendanceIssuesCompanion(comment: Value(r.comment)));
          }
        }
      }
    });
  }

  // Helper for JSON
  Map<String, dynamic> issueToJson(AttendanceIssue issue) => {
        'timestamp': issue.timestamp.toIso8601String(),
        'label': issue.label,
        'comment': issue.comment,
      };

  AttendanceIssue issueFromJson(Map<String, dynamic> j) => AttendanceIssue(
        id: -1, // Database will assign on insert
        timestamp: DateTime.parse(j['timestamp'] as String),
        label: j['label'] as String,
        comment: j['comment'] as String?,
      );
}
