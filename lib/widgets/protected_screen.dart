import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/debug_settings.dart';
import '../app/providers.dart';

class _ProtectionController {
  _ProtectionController(this._ref) {
    _ref.listen(
      debugSettingsProvider.select((s) => s.allowScreenshots),
      (_, _) => _apply(),
    );
  }

  final Ref _ref;
  int _holders = 0;

  void acquire() {
    _holders++;
    _apply();
  }

  void release() {
    _holders--;
    _apply();
  }

  void _apply() {
    final allowed = _ref.read(debugSettingsProvider).allowScreenshots;
    unawaited(
      _ref.read(screenPrivacyProvider).setProtected(_holders > 0 && !allowed),
    );
  }
}

final _protectionProvider = Provider(_ProtectionController.new);

class ProtectedScreen extends ConsumerStatefulWidget {
  const ProtectedScreen({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ProtectedScreen> createState() => _ProtectedScreenState();
}

class _ProtectedScreenState extends ConsumerState<ProtectedScreen> {
  late final _ProtectionController _protection;

  @override
  void initState() {
    super.initState();
    _protection = ref.read(_protectionProvider)..acquire();
  }

  @override
  void dispose() {
    _protection.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
