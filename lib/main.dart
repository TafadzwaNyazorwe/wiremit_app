import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/preferences.dart';
import 'app/providers.dart';
import 'core/key_value_store.dart';
import 'core/secure_capture_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const store = SecureKeyValueStore();
  final preferences = await Preferences.load(store);
  unawaited(EncryptedCaptureStore(store).purge().catchError((Object _) {}));
  runApp(
    ProviderScope(
      overrides: [
        keyValueStoreProvider.overrideWithValue(store),
        preferencesProvider.overrideWith(
          () => PreferencesController(preferences),
        ),
      ],
      child: const WiremitApp(),
    ),
  );
}
