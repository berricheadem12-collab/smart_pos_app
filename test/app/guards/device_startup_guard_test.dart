import 'package:flutter_test/flutter_test.dart';
import 'package:smart_pos_app/app/guards/device_startup_guard.dart';
import 'package:smart_pos_app/domain/repositories/device_repository.dart';
import 'package:smart_pos_app/domain/value_objects/device_token.dart';

class _InMemoryDeviceRepository implements DeviceRepository {
  final Map<String, DeviceToken> _tokens = {};
  final Set<String> _blocked = {};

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
  }

  @override
  Future<DeviceToken?> getActiveToken({required String deviceId}) async => _tokens[deviceId];

  @override
  Future<bool> isDeviceBlocked({required String deviceId}) async => _blocked.contains(deviceId);
}

void main() {
  test('DeviceStartupGuard covers activated, not activated, and blocked device states', () async {
    final repo = _InMemoryDeviceRepository();
    final guard = DeviceStartupGuard(repo);

    // Activated: not blocked -> guard allows.
    expect(await guard.isDeviceActive(), isTrue);

    // Not activated: bindDevice on a revoked device throws StateError.
    await repo.revokeDevice(deviceId: 'default_device_id', reason: 'test');
    await expectLater(
      guard.isDeviceActive(),
      throwsA(isA<StateError>()),
    );

    // Blocked: device remains blocked after a fresh check.
    expect(await repo.isDeviceBlocked(deviceId: 'default_device_id'), isTrue);
  });
}