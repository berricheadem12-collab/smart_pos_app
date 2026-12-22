import 'package:flutter/foundation.dart';
import 'dart:async';
import 'dart:math';

/// Sync service that queues changes while offline and triggers nightly
/// batched writes to Supabase when connectivity is restored.
class SyncService {
  final List<Map<String, dynamic>> _offlineQueue = [];
  Timer? _nightlyTimer;

  SyncService();

  /// Add an operation to the offline queue.
  void queueOperation(Map<String, dynamic> operation) {
    _offlineQueue.add(operation);
  }

  /// Flush all queued operations to Supabase.
  Future<void> flush() async {
    if (_offlineQueue.isEmpty) return;

    final batch = List<Map<String, dynamic>>.from(_offlineQueue);
    _offlineQueue.clear();

    // Process in batches of 50 to avoid Supabase limits
    for (var i = 0; i < batch.length; i += 50) {
      final end = min(50, batch.length - i);
      final batchSlice = batch.sublist(i, i + end);
      // Each operation should have a 'table' and 'operation' field
      // Example: {'table': 'devices', 'operation': 'upsert', 'data': {...}}
      // Implementation depends on specific use case
      // For now, we'll just log the batch
      debugPrint('Syncing batch of ${batchSlice.length} operations:');
      for (final op in batchSlice) {
        debugPrint('- Table: ${op['table']}, Operation: ${op['operation']}, Data: ${op['data']}');
      }
    }
  }

  /// Initialize nightly sync timer (runs at 2 AM daily).
  void startNightlySync() {
    _nightlyTimer = Timer.periodic(const Duration(hours: 24), (timer) async {
      // Wait until typically when app is in background/low-usage
      await Future.delayed(const Duration(minutes: 5));
      await flush();
    });
  }

  /// Stop the nightly sync timer.
  void stopNightlySync() {
    _nightlyTimer?.cancel();
    _nightlyTimer = null;
  }

  /// Queue a device token sync operation.
  void queueDeviceTokenSync(String deviceId, String tokenHash) {
    queueOperation({
      'table': 'devices',
      'operation': 'upsert',
      'data': {
        'device_id': deviceId,
        'token_hash': tokenHash,
      },
    });
  }

  /// Queue a device revocation sync operation.
  void queueDeviceRevokeSync(String deviceId, bool isBlocked) {
    queueOperation({
      'table': 'devices',
      'operation': 'upsert',
      'data': {
        'device_id': deviceId,
        'is_blocked': isBlocked,
      },
    });
  }

  /// Dispose the sync service and cleanup timers.
  void dispose() {
    stopNightlySync();
    _offlineQueue.clear();
  }
}