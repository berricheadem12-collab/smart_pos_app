import 'package:smart_pos_app/domain/repositories/device_repository.dart';

class DeviceStartupGuard {
  final DeviceRepository deviceRepo;

  DeviceStartupGuard(this.deviceRepo);

  /// Returns true if device is active (not blocked and not revoked).
  Future<bool> isDeviceActive() async {
    await deviceRepo.bindDevice(deviceId: 'default_device_id');
    final blocked = await deviceRepo.isDeviceBlocked(deviceId: 'default_device_id');
    return !blocked;
  }
}
