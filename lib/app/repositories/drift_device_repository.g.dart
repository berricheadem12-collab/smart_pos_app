// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'drift_device_repository.dart';

// ignore_for_file: type=lint
class $DeviceTokenTableTable extends DeviceTokenTable
    with TableInfo<$DeviceTokenTableTable, DeviceTokenTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeviceTokenTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tokenHashMeta = const VerificationMeta(
    'tokenHash',
  );
  @override
  late final GeneratedColumn<String> tokenHash = GeneratedColumn<String>(
    'token_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isBlockedMeta = const VerificationMeta(
    'isBlocked',
  );
  @override
  late final GeneratedColumn<bool> isBlocked = GeneratedColumn<bool>(
    'is_blocked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_blocked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _revokedAtMeta = const VerificationMeta(
    'revokedAt',
  );
  @override
  late final GeneratedColumn<DateTime> revokedAt = GeneratedColumn<DateTime>(
    'revoked_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSyncedAtMeta = const VerificationMeta(
    'lastSyncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
    'last_synced_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: Constant(DateTime.now()),
  );
  @override
  List<GeneratedColumn> get $columns => [
    deviceId,
    tokenHash,
    isBlocked,
    revokedAt,
    lastSyncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'device_token_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeviceTokenTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    }
    if (data.containsKey('token_hash')) {
      context.handle(
        _tokenHashMeta,
        tokenHash.isAcceptableOrUnknown(data['token_hash']!, _tokenHashMeta),
      );
    }
    if (data.containsKey('is_blocked')) {
      context.handle(
        _isBlockedMeta,
        isBlocked.isAcceptableOrUnknown(data['is_blocked']!, _isBlockedMeta),
      );
    }
    if (data.containsKey('revoked_at')) {
      context.handle(
        _revokedAtMeta,
        revokedAt.isAcceptableOrUnknown(data['revoked_at']!, _revokedAtMeta),
      );
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
        _lastSyncedAtMeta,
        lastSyncedAt.isAcceptableOrUnknown(
          data['last_synced_at']!,
          _lastSyncedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  DeviceTokenTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeviceTokenTableData(
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      ),
      tokenHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token_hash'],
      ),
      isBlocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_blocked'],
      )!,
      revokedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}revoked_at'],
      ),
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_synced_at'],
      )!,
    );
  }

  @override
  $DeviceTokenTableTable createAlias(String alias) {
    return $DeviceTokenTableTable(attachedDatabase, alias);
  }
}

class DeviceTokenTableData extends DataClass
    implements Insertable<DeviceTokenTableData> {
  final String? deviceId;
  final String? tokenHash;
  final bool isBlocked;
  final DateTime? revokedAt;
  final DateTime lastSyncedAt;
  const DeviceTokenTableData({
    this.deviceId,
    this.tokenHash,
    required this.isBlocked,
    this.revokedAt,
    required this.lastSyncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || deviceId != null) {
      map['device_id'] = Variable<String>(deviceId);
    }
    if (!nullToAbsent || tokenHash != null) {
      map['token_hash'] = Variable<String>(tokenHash);
    }
    map['is_blocked'] = Variable<bool>(isBlocked);
    if (!nullToAbsent || revokedAt != null) {
      map['revoked_at'] = Variable<DateTime>(revokedAt);
    }
    map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    return map;
  }

  DeviceTokenTableCompanion toCompanion(bool nullToAbsent) {
    return DeviceTokenTableCompanion(
      deviceId: deviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(deviceId),
      tokenHash: tokenHash == null && nullToAbsent
          ? const Value.absent()
          : Value(tokenHash),
      isBlocked: Value(isBlocked),
      revokedAt: revokedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(revokedAt),
      lastSyncedAt: Value(lastSyncedAt),
    );
  }

  factory DeviceTokenTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeviceTokenTableData(
      deviceId: serializer.fromJson<String?>(json['deviceId']),
      tokenHash: serializer.fromJson<String?>(json['tokenHash']),
      isBlocked: serializer.fromJson<bool>(json['isBlocked']),
      revokedAt: serializer.fromJson<DateTime?>(json['revokedAt']),
      lastSyncedAt: serializer.fromJson<DateTime>(json['lastSyncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'deviceId': serializer.toJson<String?>(deviceId),
      'tokenHash': serializer.toJson<String?>(tokenHash),
      'isBlocked': serializer.toJson<bool>(isBlocked),
      'revokedAt': serializer.toJson<DateTime?>(revokedAt),
      'lastSyncedAt': serializer.toJson<DateTime>(lastSyncedAt),
    };
  }

  DeviceTokenTableData copyWith({
    Value<String?> deviceId = const Value.absent(),
    Value<String?> tokenHash = const Value.absent(),
    bool? isBlocked,
    Value<DateTime?> revokedAt = const Value.absent(),
    DateTime? lastSyncedAt,
  }) => DeviceTokenTableData(
    deviceId: deviceId.present ? deviceId.value : this.deviceId,
    tokenHash: tokenHash.present ? tokenHash.value : this.tokenHash,
    isBlocked: isBlocked ?? this.isBlocked,
    revokedAt: revokedAt.present ? revokedAt.value : this.revokedAt,
    lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
  );
  DeviceTokenTableData copyWithCompanion(DeviceTokenTableCompanion data) {
    return DeviceTokenTableData(
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      tokenHash: data.tokenHash.present ? data.tokenHash.value : this.tokenHash,
      isBlocked: data.isBlocked.present ? data.isBlocked.value : this.isBlocked,
      revokedAt: data.revokedAt.present ? data.revokedAt.value : this.revokedAt,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeviceTokenTableData(')
          ..write('deviceId: $deviceId, ')
          ..write('tokenHash: $tokenHash, ')
          ..write('isBlocked: $isBlocked, ')
          ..write('revokedAt: $revokedAt, ')
          ..write('lastSyncedAt: $lastSyncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(deviceId, tokenHash, isBlocked, revokedAt, lastSyncedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeviceTokenTableData &&
          other.deviceId == this.deviceId &&
          other.tokenHash == this.tokenHash &&
          other.isBlocked == this.isBlocked &&
          other.revokedAt == this.revokedAt &&
          other.lastSyncedAt == this.lastSyncedAt);
}

class DeviceTokenTableCompanion extends UpdateCompanion<DeviceTokenTableData> {
  final Value<String?> deviceId;
  final Value<String?> tokenHash;
  final Value<bool> isBlocked;
  final Value<DateTime?> revokedAt;
  final Value<DateTime> lastSyncedAt;
  final Value<int> rowid;
  const DeviceTokenTableCompanion({
    this.deviceId = const Value.absent(),
    this.tokenHash = const Value.absent(),
    this.isBlocked = const Value.absent(),
    this.revokedAt = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeviceTokenTableCompanion.insert({
    this.deviceId = const Value.absent(),
    this.tokenHash = const Value.absent(),
    this.isBlocked = const Value.absent(),
    this.revokedAt = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  static Insertable<DeviceTokenTableData> custom({
    Expression<String>? deviceId,
    Expression<String>? tokenHash,
    Expression<bool>? isBlocked,
    Expression<DateTime>? revokedAt,
    Expression<DateTime>? lastSyncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (deviceId != null) 'device_id': deviceId,
      if (tokenHash != null) 'token_hash': tokenHash,
      if (isBlocked != null) 'is_blocked': isBlocked,
      if (revokedAt != null) 'revoked_at': revokedAt,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeviceTokenTableCompanion copyWith({
    Value<String?>? deviceId,
    Value<String?>? tokenHash,
    Value<bool>? isBlocked,
    Value<DateTime?>? revokedAt,
    Value<DateTime>? lastSyncedAt,
    Value<int>? rowid,
  }) {
    return DeviceTokenTableCompanion(
      deviceId: deviceId ?? this.deviceId,
      tokenHash: tokenHash ?? this.tokenHash,
      isBlocked: isBlocked ?? this.isBlocked,
      revokedAt: revokedAt ?? this.revokedAt,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (tokenHash.present) {
      map['token_hash'] = Variable<String>(tokenHash.value);
    }
    if (isBlocked.present) {
      map['is_blocked'] = Variable<bool>(isBlocked.value);
    }
    if (revokedAt.present) {
      map['revoked_at'] = Variable<DateTime>(revokedAt.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeviceTokenTableCompanion(')
          ..write('deviceId: $deviceId, ')
          ..write('tokenHash: $tokenHash, ')
          ..write('isBlocked: $isBlocked, ')
          ..write('revokedAt: $revokedAt, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DeviceTokenTableTable deviceTokenTable = $DeviceTokenTableTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [deviceTokenTable];
}

typedef $$DeviceTokenTableTableCreateCompanionBuilder =
    DeviceTokenTableCompanion Function({
      Value<String?> deviceId,
      Value<String?> tokenHash,
      Value<bool> isBlocked,
      Value<DateTime?> revokedAt,
      Value<DateTime> lastSyncedAt,
      Value<int> rowid,
    });
typedef $$DeviceTokenTableTableUpdateCompanionBuilder =
    DeviceTokenTableCompanion Function({
      Value<String?> deviceId,
      Value<String?> tokenHash,
      Value<bool> isBlocked,
      Value<DateTime?> revokedAt,
      Value<DateTime> lastSyncedAt,
      Value<int> rowid,
    });

class $$DeviceTokenTableTableFilterComposer
    extends Composer<_$AppDatabase, $DeviceTokenTableTable> {
  $$DeviceTokenTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tokenHash => $composableBuilder(
    column: $table.tokenHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBlocked => $composableBuilder(
    column: $table.isBlocked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get revokedAt => $composableBuilder(
    column: $table.revokedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DeviceTokenTableTableOrderingComposer
    extends Composer<_$AppDatabase, $DeviceTokenTableTable> {
  $$DeviceTokenTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tokenHash => $composableBuilder(
    column: $table.tokenHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBlocked => $composableBuilder(
    column: $table.isBlocked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get revokedAt => $composableBuilder(
    column: $table.revokedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DeviceTokenTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeviceTokenTableTable> {
  $$DeviceTokenTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get tokenHash =>
      $composableBuilder(column: $table.tokenHash, builder: (column) => column);

  GeneratedColumn<bool> get isBlocked =>
      $composableBuilder(column: $table.isBlocked, builder: (column) => column);

  GeneratedColumn<DateTime> get revokedAt =>
      $composableBuilder(column: $table.revokedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );
}

class $$DeviceTokenTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DeviceTokenTableTable,
          DeviceTokenTableData,
          $$DeviceTokenTableTableFilterComposer,
          $$DeviceTokenTableTableOrderingComposer,
          $$DeviceTokenTableTableAnnotationComposer,
          $$DeviceTokenTableTableCreateCompanionBuilder,
          $$DeviceTokenTableTableUpdateCompanionBuilder,
          (
            DeviceTokenTableData,
            BaseReferences<
              _$AppDatabase,
              $DeviceTokenTableTable,
              DeviceTokenTableData
            >,
          ),
          DeviceTokenTableData,
          PrefetchHooks Function()
        > {
  $$DeviceTokenTableTableTableManager(
    _$AppDatabase db,
    $DeviceTokenTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeviceTokenTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeviceTokenTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeviceTokenTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> deviceId = const Value.absent(),
                Value<String?> tokenHash = const Value.absent(),
                Value<bool> isBlocked = const Value.absent(),
                Value<DateTime?> revokedAt = const Value.absent(),
                Value<DateTime> lastSyncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeviceTokenTableCompanion(
                deviceId: deviceId,
                tokenHash: tokenHash,
                isBlocked: isBlocked,
                revokedAt: revokedAt,
                lastSyncedAt: lastSyncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String?> deviceId = const Value.absent(),
                Value<String?> tokenHash = const Value.absent(),
                Value<bool> isBlocked = const Value.absent(),
                Value<DateTime?> revokedAt = const Value.absent(),
                Value<DateTime> lastSyncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeviceTokenTableCompanion.insert(
                deviceId: deviceId,
                tokenHash: tokenHash,
                isBlocked: isBlocked,
                revokedAt: revokedAt,
                lastSyncedAt: lastSyncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeviceTokenTableTable, DeviceTokenTableData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $DeviceTokenTableTable,
                    DeviceTokenTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DeviceTokenTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DeviceTokenTableTable,
      DeviceTokenTableData,
      $$DeviceTokenTableTableFilterComposer,
      $$DeviceTokenTableTableOrderingComposer,
      $$DeviceTokenTableTableAnnotationComposer,
      $$DeviceTokenTableTableCreateCompanionBuilder,
      $$DeviceTokenTableTableUpdateCompanionBuilder,
      (
        DeviceTokenTableData,
        BaseReferences<
          _$AppDatabase,
          $DeviceTokenTableTable,
          DeviceTokenTableData
        >,
      ),
      DeviceTokenTableData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$DeviceTokenTableTableTableManager get deviceTokenTable =>
      $$DeviceTokenTableTableTableManager(_db, _db.deviceTokenTable);
}
