import 'package:flutter/foundation.dart';
import 'package:wm_ui/wm_ui.dart';

abstract interface class WalletPlatform {
  WmWalletBrand get brand;

  String get name;

  factory WalletPlatform.of(TargetPlatform platform) =>
      platform == TargetPlatform.iOS
      ? const AppleWalletPlatform()
      : const GoogleWalletPlatform();
}

class GoogleWalletPlatform implements WalletPlatform {
  const GoogleWalletPlatform();

  @override
  WmWalletBrand get brand => WmWalletBrand.google;

  @override
  String get name => 'Google Wallet';
}

class AppleWalletPlatform implements WalletPlatform {
  const AppleWalletPlatform();

  @override
  WmWalletBrand get brand => WmWalletBrand.apple;

  @override
  String get name => 'Apple Wallet';
}
