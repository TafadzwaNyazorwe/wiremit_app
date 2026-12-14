import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:permission_handler/permission_handler.dart';

enum AuthOutcome { success, cancelled, notSetUp, lockedOut, failed }

abstract interface class DeviceAuthenticator {
  Future<AuthOutcome> authenticate(String reason);
}

class LocalDeviceAuthenticator implements DeviceAuthenticator {
  LocalDeviceAuthenticator([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<AuthOutcome> authenticate(String reason) async {
    try {
      final passed = await _auth.authenticate(
        localizedReason: reason,
        persistAcrossBackgrounding: true,
      );
      return passed ? AuthOutcome.success : AuthOutcome.cancelled;
    } on LocalAuthException catch (error) {
      return switch (error.code) {
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout => AuthOutcome.cancelled,
        LocalAuthExceptionCode.noCredentialsSet ||
        LocalAuthExceptionCode.noBiometricsEnrolled ||
        LocalAuthExceptionCode.noBiometricHardware => AuthOutcome.notSetUp,
        LocalAuthExceptionCode.temporaryLockout ||
        LocalAuthExceptionCode.biometricLockout => AuthOutcome.lockedOut,
        _ => AuthOutcome.failed,
      };
    } on PlatformException {
      return AuthOutcome.failed;
    }
  }
}

enum CameraAccess { granted, denied, permanentlyDenied }

abstract interface class CameraPermission {
  Future<CameraAccess> check();

  Future<CameraAccess> request();

  Future<void> openSettings();
}

class DeviceCameraPermission implements CameraPermission {
  const DeviceCameraPermission();

  @override
  Future<CameraAccess> check() async => _map(await Permission.camera.status);

  @override
  Future<CameraAccess> request() async =>
      _map(await Permission.camera.request());

  @override
  Future<void> openSettings() async {
    await openAppSettings();
  }

  CameraAccess _map(PermissionStatus status) => switch (status) {
    PermissionStatus.granted ||
    PermissionStatus.limited => CameraAccess.granted,
    PermissionStatus.permanentlyDenied ||
    PermissionStatus.restricted => CameraAccess.permanentlyDenied,
    _ => CameraAccess.denied,
  };
}

abstract interface class ScreenPrivacy {
  Future<void> setProtected(bool value);
}

class PlatformScreenPrivacy implements ScreenPrivacy {
  const PlatformScreenPrivacy();

  static const _channel = MethodChannel('wiremit/screen_privacy');

  @override
  Future<void> setProtected(bool value) async {
    try {
      await _channel.invokeMethod<void>('setProtected', value);
    } on MissingPluginException {
      return;
    }
  }
}
