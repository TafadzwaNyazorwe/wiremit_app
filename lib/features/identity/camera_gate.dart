import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/debug_settings.dart';
import '../../app/providers.dart';
import '../../core/capture_device.dart';
import '../../core/device_services.dart';

class CameraGate extends ConsumerStatefulWidget {
  const CameraGate({
    super.key,
    required this.lens,
    required this.reason,
    required this.builder,
  });

  final CaptureLens lens;
  final String reason;
  final Widget Function(
    BuildContext context,
    CaptureDevice? device,
    Widget? notice,
  )
  builder;

  @override
  ConsumerState<CameraGate> createState() => _CameraGateState();
}

class _CameraGateState extends ConsumerState<CameraGate> {
  late final AppLifecycleListener _lifecycle;
  CaptureDevice? _device;
  CameraAccess? _access;
  bool _asked = false;
  bool _stopped = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () {
        if (_device == null) return;
        _stopped = true;
        unawaited(_device!.stop());
      },
      onResume: _onResume,
    );
    unawaited(_check());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _device?.dispose();
    super.dispose();
  }

  void _onResume() {
    if (_stopped) {
      _stopped = false;
      unawaited(_device?.start(widget.lens));
    } else if (_device == null && _access == CameraAccess.permanentlyDenied) {
      unawaited(_check());
    }
  }

  Future<void> _check() async {
    final access = ref.read(debugSettingsProvider).simulateCamera
        ? CameraAccess.granted
        : await ref.read(cameraPermissionProvider).check();
    if (_asked && access == CameraAccess.denied) return;
    _apply(access);
  }

  Future<void> _request() async {
    final access = await ref.read(cameraPermissionProvider).request();
    _asked = true;
    _apply(access);
  }

  void _apply(CameraAccess access) {
    if (!mounted) return;
    setState(() => _access = access);
    if (access == CameraAccess.granted && _device == null) {
      final device = ref.read(captureDeviceFactoryProvider)();
      setState(() => _device = device);
      unawaited(device.start(widget.lens));
    }
  }

  @override
  Widget build(BuildContext context) {
    final device = _device;
    if (device != null) {
      return ListenableBuilder(
        listenable: device,
        builder: (context, _) => widget.builder(context, device, null),
      );
    }
    return widget.builder(context, null, _notice());
  }

  Widget _notice() => switch (_access) {
    null || CameraAccess.granted => const WmSkeletonGroup(
      label: 'Starting camera',
      child: WmSkeleton(height: 240, radius: WmRadius.card),
    ),
    CameraAccess.denied => WmSurface(
      child: WmMessage(
        icon: WmIcons.camera,
        tone: _asked ? WmTone.warning : WmTone.accent,
        title: _asked ? 'Camera is off' : 'Use your camera',
        body: _asked
            ? 'We cannot continue this step without it. ${widget.reason}'
            : widget.reason,
        actions: [
          WmButton.primary(
            label: _asked ? 'Ask again' : 'Continue',
            onPressed: _request,
          ),
        ],
      ),
    ),
    CameraAccess.permanentlyDenied => WmSurface(
      child: WmMessage(
        icon: WmIcons.camera,
        tone: WmTone.warning,
        title: 'Camera is blocked',
        body:
            'Open settings, choose Permissions, then allow Camera. '
            'You will come back to this step.',
        actions: [
          WmButton.primary(
            label: 'Open settings',
            onPressed: ref.read(cameraPermissionProvider).openSettings,
          ),
        ],
      ),
    ),
  };
}
