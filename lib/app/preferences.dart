import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/key_value_store.dart';
import '../domain/models.dart';
import 'providers.dart';

@immutable
class Preferences {
  const Preferences({
    this.themeMode = ThemeMode.system,
    this.balanceHidden = false,
    this.identity = IdentityStatus.notStarted,
    this.wallet = WalletStatus.notAdded,
  });

  factory Preferences.fromMap(Map<String, String> map) => Preferences(
    themeMode: ThemeMode.values.asNameMap()[map[themeKey]] ?? ThemeMode.system,
    balanceHidden: map[balanceKey] == 'true',
    identity:
        IdentityStatus.values.asNameMap()[map[identityKey]] ??
        IdentityStatus.notStarted,
    wallet:
        WalletStatus.values.asNameMap()[map[walletKey]] ??
        WalletStatus.notAdded,
  );

  static const themeKey = 'theme_mode';
  static const balanceKey = 'balance_hidden';
  static const identityKey = 'identity_status';
  static const walletKey = 'wallet_status';

  final ThemeMode themeMode;
  final bool balanceHidden;
  final IdentityStatus identity;
  final WalletStatus wallet;

  Preferences copyWith({
    ThemeMode? themeMode,
    bool? balanceHidden,
    IdentityStatus? identity,
    WalletStatus? wallet,
  }) => Preferences(
    themeMode: themeMode ?? this.themeMode,
    balanceHidden: balanceHidden ?? this.balanceHidden,
    identity: identity ?? this.identity,
    wallet: wallet ?? this.wallet,
  );

  static Future<Preferences> load(KeyValueStore store) async {
    try {
      final values = await store.readAll().timeout(const Duration(seconds: 2));
      return Preferences.fromMap(values);
    } on Exception {
      return const Preferences();
    }
  }
}

class PreferencesController extends Notifier<Preferences> {
  PreferencesController([this._initial = const Preferences()]);

  final Preferences _initial;

  @override
  Preferences build() => _initial;

  void setThemeMode(ThemeMode value) {
    state = state.copyWith(themeMode: value);
    _save(Preferences.themeKey, value.name);
  }

  void toggleBalance() {
    state = state.copyWith(balanceHidden: !state.balanceHidden);
    _save(Preferences.balanceKey, '${state.balanceHidden}');
  }

  void setIdentity(IdentityStatus value) {
    state = state.copyWith(identity: value);
    _save(Preferences.identityKey, value.name);
  }

  void setWallet(WalletStatus value) {
    state = state.copyWith(wallet: value);
    _save(Preferences.walletKey, value.name);
  }

  void _save(String key, String value) {
    unawaited(
      ref
          .read(keyValueStoreProvider)
          .write(key, value)
          .catchError((Object _) {}),
    );
  }
}

final preferencesProvider =
    NotifierProvider<PreferencesController, Preferences>(
      PreferencesController.new,
    );
