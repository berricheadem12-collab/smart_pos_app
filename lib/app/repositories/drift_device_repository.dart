import 'package:drift/drift.dart';
import 'package:smart_pos_app/domain/repositories/device_repository.dart';
import 'package:smart_pos_app/domain/value_objects/device_token.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/sync_service.dart';

part 'drift_device_repository.g.dart';

class DeviceTokenTable extends Table {
  TextColumn get deviceId => text().nullable()();
  TextColumn get tokenHash => text().nullable()();
  BoolColumn get isBlocked => boolean().withDefault(const Constant(false))();
  DateTimeColumn get revokedAt => dateTime().nullable()();
  DateTimeColumn get lastSyncedAt => dateTime().withDefault(Constant(DateTime.now()))();
}

/// Drift database instance (requires `drift_codegen` to generate `_$AppDatabase`).
@DriftDatabase(tables: [DeviceTokenTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;
}

class DriftDeviceRepository implements DeviceRepository {
  final AppDatabase _db;
  final SyncService _syncService;
  final SupabaseClient? _supabase;

  DriftDeviceRepository(this._db, [SyncService? syncService, SupabaseClient? supabase])
  : _syncService = syncService ?? SyncService(),
    _supabase = supabase ?? _trySupabaseClient();

static SupabaseClient? _trySupabaseClient() {
try {
  return Supabase.instance.client;
} catch (_) {
  return null;
}
}

  @override
  Future<DeviceToken> bindDevice({required String deviceId}) async {
    final token = DeviceToken.generate();
    await _db.into(_db.deviceTokenTable).insert(
      DeviceTokenTableCompanion(
        deviceId: Value(deviceId),
        tokenHash: Value(token.tokenHash),
        isBlocked: Value(false),
        revokedAt: Value(null),
        lastSyncedAt: Value(DateTime.now()),
      ),
    );
    // Sync only token_hash to Supabase; other fields stay local.
    _syncService.queueDeviceTokenSync(deviceId, token.tokenHash);
    if (_supabase != null) { await _supabase.from('devices').upsert({
      'device_id': deviceId,
      'token_hash': token.tokenHash,
    }); }
    return token;
  }

  @override
  Future<DeviceToken> rotateToken({required String deviceId}) async {
    final token = DeviceToken.generate();
    await _db.into(_db.deviceTokenTable).insert(
      DeviceTokenTableCompanion(
        deviceId: Value(deviceId),
        tokenHash: Value(token.tokenHash),
        isBlocked: Value(false),
        revokedAt: Value(null),
        lastSyncedAt: Value(DateTime.now()),
      ),
    );
    _syncService.queueDeviceTokenSync(deviceId, token.tokenHash);
    if (_supabase != null) { await _supabase.from('devices').upsert({
      'device_id': deviceId,
      'token_hash': token.tokenHash,
    }); }
    return token;
  }

  @override
  Future<void> revokeDevice({required String deviceId, String? reason}) async {
    await _db.update(_db.deviceTokenTable).replace(
      DeviceTokenTableCompanion(
        deviceId: Value(deviceId),
        tokenHash: Value(''),
        isBlocked: Value(true),
        revokedAt: Value(DateTime.now()),
        lastSyncedAt: Value(DateTime.now()),
      ),
    );
    _syncService.queueDeviceRevokeSync(deviceId, true);
    if (_supabase != null) { await _supabase.from('devices').upsert({
      'device_id': deviceId,
      'is_blocked': true,
      'revoked_at': DateTime.now().toIso8601String(),
    }); }
  }

  @override
  Future<DeviceToken?> getActiveToken({required String deviceId}) async {
    final rows = await (_db.select(_db.deviceTokenTable)..where((t) => t.deviceId.equals(deviceId))).get();
    if (rows.isEmpty) return null;
    final r = rows.first;
    return DeviceToken(
      rawToken: (r.deviceId ?? ''),
      tokenHash: (r.tokenHash ?? ''),
      createdAt: r.lastSyncedAt,
    );
  }

  @override
  Future<bool> isDeviceBlocked({required String deviceId}) async {
    final rows = await (_db.select(_db.deviceTokenTable)..where((t) => t.deviceId.equals(deviceId))).get();
    return rows.isNotEmpty && rows.first.isBlocked;
  }
}
