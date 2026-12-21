import '../value_objects/device_token.dart';

abstract class DeviceRepository {
  Future<DeviceToken> bindDevice({required String deviceId});
  Future<DeviceToken> rotateToken({required String deviceId});
  Future<void> revokeDevice({required String deviceId, String? reason});
  Future<DeviceToken?> getActiveToken({required String deviceId});
  Future<bool> isDeviceBlocked({required String deviceId});
}
