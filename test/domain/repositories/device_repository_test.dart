import 'package:flutter_test/flutter_test.dart';
import 'package:smart_pos_app/domain/repositories/device_repository.dart';
import 'package:smart_pos_app/domain/value_objects/device_token.dart';

class _InMemoryDeviceRepository implements DeviceRepository {
  final Map<String, DeviceToken> _tokens = {};
  final Set<String> _blocked = {};
  final Map<String, String?> _reasons = {};

  @override
  Future<DeviceToken> bindDevice({required String deviceId}) async {
    if (_blocked.contains(deviceId)) throw StateError('Blocked');
    final t = DeviceToken.generate();
    _tokens[deviceId] = t;
    return t;
  }

  @override
  Future<DeviceToken> rotateToken({required String deviceId}) async {
    if (_blocked.contains(deviceId)) throw StateError('Blocked');
    final t = DeviceToken.generate();
    _tokens[deviceId] = t;
    return t;
  }

  @override
  Future<void> revokeDevice({required String deviceId, String? reason}) async {
    _tokens.remove(deviceId);
    _blocked.add(deviceId);
    _reasons[deviceId] = reason;
  }

  @override
  Future<DeviceToken?> getActiveToken({required String deviceId}) async => _tokens[deviceId];

  @override
  Future<bool> isDeviceBlocked({required String deviceId}) async => _blocked.contains(deviceId);
}

void main() {
  test('DeviceToken serializes and deserializes via toJson/fromJson', () {
    final original = DeviceToken.generate(createdAt: DateTime.utc(2026, 12, 21, 15, 0, 0));
    final json = original.toJson();
    final restored = DeviceToken.fromJson(json);
    expect(restored.rawToken, equals(original.rawToken));
    expect(restored.tokenHash, equals(original.tokenHash));
    expect(restored.createdAt, equals(original.createdAt));
  });

  test('binds, rotates, and revokes device token', () async {
    final repo = _InMemoryDeviceRepository();
    final t1 = await repo.bindDevice(deviceId: 'pos-1');
    final t2 = await repo.rotateToken(deviceId: 'pos-1');
    expect(t2.rawToken, isNot(equals(t1.rawToken)));
    await repo.revokeDevice(deviceId: 'pos-1', reason: 'lost');
    expect(await repo.isDeviceBlocked(deviceId: 'pos-1'), isTrue);
    expect(await repo.getActiveToken(deviceId: 'pos-1'), isNull);
    expect(() => repo.bindDevice(deviceId: 'pos-1'), throwsA(isA<StateError>()));
  });

  test('rejects rotateToken on a blocked device', () async {
    final repo = _InMemoryDeviceRepository();
    await repo.bindDevice(deviceId: 'pos-2');
    await repo.revokeDevice(deviceId: 'pos-2', reason: 'compromised');
    expect(() => repo.rotateToken(deviceId: 'pos-2'), throwsA(isA<StateError>()));
  });
}
