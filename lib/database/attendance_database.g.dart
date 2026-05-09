// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_database.dart';

// ignore_for_file: type=lint
class $AttendanceIssuesTable extends AttendanceIssues
    with TableInfo<$AttendanceIssuesTable, AttendanceIssue> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttendanceIssuesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _commentMeta = const VerificationMeta(
    'comment',
  );
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
    'comment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, timestamp, label, comment];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attendance_issues';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttendanceIssue> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('comment')) {
      context.handle(
        _commentMeta,
        comment.isAcceptableOrUnknown(data['comment']!, _commentMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AttendanceIssue map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttendanceIssue(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      comment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment'],
      ),
    );
  }

  @override
  $AttendanceIssuesTable createAlias(String alias) {
    return $AttendanceIssuesTable(attachedDatabase, alias);
  }
}

class AttendanceIssue extends DataClass implements Insertable<AttendanceIssue> {
  final int id;
  final DateTime timestamp;
  final String label;
  final String? comment;
  const AttendanceIssue({
    required this.id,
    required this.timestamp,
    required this.label,
    this.comment,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['label'] = Variable<String>(label);
    if (!nullToAbsent || comment != null) {
      map['comment'] = Variable<String>(comment);
    }
    return map;
  }

  AttendanceIssuesCompanion toCompanion(bool nullToAbsent) {
    return AttendanceIssuesCompanion(
      id: Value(id),
      timestamp: Value(timestamp),
      label: Value(label),
      comment: comment == null && nullToAbsent
          ? const Value.absent()
          : Value(comment),
    );
  }

  factory AttendanceIssue.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttendanceIssue(
      id: serializer.fromJson<int>(json['id']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      label: serializer.fromJson<String>(json['label']),
      comment: serializer.fromJson<String?>(json['comment']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'label': serializer.toJson<String>(label),
      'comment': serializer.toJson<String?>(comment),
    };
  }

  AttendanceIssue copyWith({
    int? id,
    DateTime? timestamp,
    String? label,
    Value<String?> comment = const Value.absent(),
  }) => AttendanceIssue(
    id: id ?? this.id,
    timestamp: timestamp ?? this.timestamp,
    label: label ?? this.label,
    comment: comment.present ? comment.value : this.comment,
  );
  AttendanceIssue copyWithCompanion(AttendanceIssuesCompanion data) {
    return AttendanceIssue(
      id: data.id.present ? data.id.value : this.id,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      label: data.label.present ? data.label.value : this.label,
      comment: data.comment.present ? data.comment.value : this.comment,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceIssue(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('label: $label, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, timestamp, label, comment);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttendanceIssue &&
          other.id == this.id &&
          other.timestamp == this.timestamp &&
          other.label == this.label &&
          other.comment == this.comment);
}

class AttendanceIssuesCompanion extends UpdateCompanion<AttendanceIssue> {
  final Value<int> id;
  final Value<DateTime> timestamp;
  final Value<String> label;
  final Value<String?> comment;
  const AttendanceIssuesCompanion({
    this.id = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.label = const Value.absent(),
    this.comment = const Value.absent(),
  });
  AttendanceIssuesCompanion.insert({
    this.id = const Value.absent(),
    required DateTime timestamp,
    required String label,
    this.comment = const Value.absent(),
  }) : timestamp = Value(timestamp),
       label = Value(label);
  static Insertable<AttendanceIssue> custom({
    Expression<int>? id,
    Expression<DateTime>? timestamp,
    Expression<String>? label,
    Expression<String>? comment,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (timestamp != null) 'timestamp': timestamp,
      if (label != null) 'label': label,
      if (comment != null) 'comment': comment,
    });
  }

  AttendanceIssuesCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? timestamp,
    Value<String>? label,
    Value<String?>? comment,
  }) {
    return AttendanceIssuesCompanion(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      label: label ?? this.label,
      comment: comment ?? this.comment,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceIssuesCompanion(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('label: $label, ')
          ..write('comment: $comment')
          ..write(')'))
        .toString();
  }
}

abstract class _$AttendanceDatabase extends GeneratedDatabase {
  _$AttendanceDatabase(QueryExecutor e) : super(e);
  $AttendanceDatabaseManager get managers => $AttendanceDatabaseManager(this);
  late final $AttendanceIssuesTable attendanceIssues = $AttendanceIssuesTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [attendanceIssues];
}

typedef $$AttendanceIssuesTableCreateCompanionBuilder =
    AttendanceIssuesCompanion Function({
      Value<int> id,
      required DateTime timestamp,
      required String label,
      Value<String?> comment,
    });
typedef $$AttendanceIssuesTableUpdateCompanionBuilder =
    AttendanceIssuesCompanion Function({
      Value<int> id,
      Value<DateTime> timestamp,
      Value<String> label,
      Value<String?> comment,
    });

class $$AttendanceIssuesTableFilterComposer
    extends Composer<_$AttendanceDatabase, $AttendanceIssuesTable> {
  $$AttendanceIssuesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get comment => $composableBuilder(
    column: $table.comment,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AttendanceIssuesTableOrderingComposer
    extends Composer<_$AttendanceDatabase, $AttendanceIssuesTable> {
  $$AttendanceIssuesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get comment => $composableBuilder(
    column: $table.comment,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AttendanceIssuesTableAnnotationComposer
    extends Composer<_$AttendanceDatabase, $AttendanceIssuesTable> {
  $$AttendanceIssuesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get comment =>
      $composableBuilder(column: $table.comment, builder: (column) => column);
}

class $$AttendanceIssuesTableTableManager
    extends
        RootTableManager<
          _$AttendanceDatabase,
          $AttendanceIssuesTable,
          AttendanceIssue,
          $$AttendanceIssuesTableFilterComposer,
          $$AttendanceIssuesTableOrderingComposer,
          $$AttendanceIssuesTableAnnotationComposer,
          $$AttendanceIssuesTableCreateCompanionBuilder,
          $$AttendanceIssuesTableUpdateCompanionBuilder,
          (
            AttendanceIssue,
            BaseReferences<
              _$AttendanceDatabase,
              $AttendanceIssuesTable,
              AttendanceIssue
            >,
          ),
          AttendanceIssue,
          PrefetchHooks Function()
        > {
  $$AttendanceIssuesTableTableManager(
    _$AttendanceDatabase db,
    $AttendanceIssuesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttendanceIssuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttendanceIssuesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttendanceIssuesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String?> comment = const Value.absent(),
              }) => AttendanceIssuesCompanion(
                id: id,
                timestamp: timestamp,
                label: label,
                comment: comment,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime timestamp,
                required String label,
                Value<String?> comment = const Value.absent(),
              }) => AttendanceIssuesCompanion.insert(
                id: id,
                timestamp: timestamp,
                label: label,
                comment: comment,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AttendanceIssuesTableProcessedTableManager =
    ProcessedTableManager<
      _$AttendanceDatabase,
      $AttendanceIssuesTable,
      AttendanceIssue,
      $$AttendanceIssuesTableFilterComposer,
      $$AttendanceIssuesTableOrderingComposer,
      $$AttendanceIssuesTableAnnotationComposer,
      $$AttendanceIssuesTableCreateCompanionBuilder,
      $$AttendanceIssuesTableUpdateCompanionBuilder,
      (
        AttendanceIssue,
        BaseReferences<
          _$AttendanceDatabase,
          $AttendanceIssuesTable,
          AttendanceIssue
        >,
      ),
      AttendanceIssue,
      PrefetchHooks Function()
    >;

class $AttendanceDatabaseManager {
  final _$AttendanceDatabase _db;
  $AttendanceDatabaseManager(this._db);
  $$AttendanceIssuesTableTableManager get attendanceIssues =>
      $$AttendanceIssuesTableTableManager(_db, _db.attendanceIssues);
}
