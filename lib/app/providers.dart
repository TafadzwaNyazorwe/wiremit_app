import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/capture_device.dart';
import '../core/device_services.dart';
import '../core/document_picker.dart';
import '../core/key_value_store.dart';
import '../core/secure_capture_store.dart';
import '../core/wallet_platform.dart';
import '../data/mock_repositories.dart';
import '../data/repositories.dart';
import 'debug_settings.dart';

final keyValueStoreProvider = Provider<KeyValueStore>(
  (ref) => const SecureKeyValueStore(),
);

final assetBundleProvider = Provider<AssetBundle>((ref) => rootBundle);

final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  final debug = ref.watch(
    debugSettingsProvider.select((s) => (s.dashboardFails, s.emptyActivity)),
  );
  return MockDashboardRepository(
    shouldFail: debug.$1,
    emptyActivity: debug.$2,
    bundle: ref.watch(assetBundleProvider),
    clock: ref.watch(clockProvider),
  );
});

final cardRepositoryProvider = Provider<CardRepository>(
  (ref) => const MockCardRepository(),
);

final walletRepositoryProvider = Provider<WalletRepository>(
  (ref) => MockWalletRepository(
    eligible: !ref.watch(
      debugSettingsProvider.select((s) => s.cardNotEligible),
    ),
  ),
);

final identityRepositoryProvider = Provider<IdentityRepository>(
  (ref) => MockIdentityRepository(
    shouldFail: ref.watch(
      debugSettingsProvider.select((s) => s.submissionFails),
    ),
  ),
);

final captureStoreProvider = Provider<CaptureStore>(
  (ref) => EncryptedCaptureStore(ref.watch(keyValueStoreProvider)),
);

final authenticatorProvider = Provider<DeviceAuthenticator>(
  (ref) => LocalDeviceAuthenticator(),
);

final cameraPermissionProvider = Provider<CameraPermission>(
  (ref) => const DeviceCameraPermission(),
);

final screenPrivacyProvider = Provider<ScreenPrivacy>(
  (ref) => const PlatformScreenPrivacy(),
);

final documentPickerProvider = Provider<DocumentPicker>(
  (ref) => const DeviceDocumentPicker(),
);

final captureDeviceFactoryProvider = Provider<CaptureDevice Function()>((ref) {
  final simulate = ref.watch(
    debugSettingsProvider.select((s) => s.simulateCamera),
  );
  return simulate ? SimulatedCaptureDevice.new : PluginCaptureDevice.new;
});

final walletPlatformProvider = Provider<WalletPlatform>(
  (ref) => WalletPlatform.of(defaultTargetPlatform),
);
