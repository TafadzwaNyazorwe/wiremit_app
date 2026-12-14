import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';
import 'package:wm_ui/wm_ui.dart';

enum CaptureLens { back, front }

enum CaptureStatus { starting, live, simulated }

abstract class CaptureDevice extends ChangeNotifier {
  CaptureStatus get status;

  bool get torchOn;

  Future<void> start(CaptureLens lens);

  Future<void> stop();

  Future<void> toggleTorch();

  Future<Uint8List> capture();

  Widget buildPreview(BuildContext context);
}

class SimulatedCaptureDevice extends CaptureDevice {
  CaptureLens _lens = CaptureLens.back;

  @override
  CaptureStatus get status => CaptureStatus.simulated;

  @override
  bool get torchOn => false;

  @override
  Future<void> start(CaptureLens lens) async => _lens = lens;

  @override
  Future<void> stop() async {}

  @override
  Future<void> toggleTorch() async {}

  @override
  Future<Uint8List> capture() => drawPlaceholder(_lens);

  @override
  Widget buildPreview(BuildContext context) => _SimulatedPreview(lens: _lens);

  static Future<Uint8List> drawPlaceholder(CaptureLens lens) async {
    const size = Size(640, 480);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const colors = WmColors.light;
    canvas.drawRect(Offset.zero & size, Paint()..color = colors.primarySoft);
    final ink = Paint()..color = colors.primaryInk;
    final centre = lens == CaptureLens.front ? 320.0 : 180.0;
    canvas.drawCircle(Offset(centre, 190), 70, ink);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(centre, 360), width: 220, height: 160),
      ink,
    );
    if (lens == CaptureLens.back) {
      for (var i = 0; i < 4; i++) {
        canvas.drawRect(Rect.fromLTWH(330, 150 + i * 56, 240, 20), ink);
      }
    }
    final image = await recorder.endRecording().toImage(640, 480);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data!.buffer.asUint8List();
  }
}

class PluginCaptureDevice extends CaptureDevice {
  static const _startTimeout = Duration(seconds: 8);

  final _fallback = SimulatedCaptureDevice();
  CameraController? _controller;
  CaptureStatus _status = CaptureStatus.starting;
  bool _torchOn = false;
  bool _disposed = false;
  int _session = 0;

  @override
  CaptureStatus get status => _status;

  @override
  bool get torchOn => _torchOn;

  @override
  Future<void> start(CaptureLens lens) async {
    final session = ++_session;
    await _release();
    _set(CaptureStatus.starting);
    await _fallback.start(lens);
    CameraController? controller;
    try {
      final cameras = await availableCameras().timeout(_startTimeout);
      final direction = lens == CaptureLens.front
          ? CameraLensDirection.front
          : CameraLensDirection.back;
      final camera = cameras.where((c) => c.lensDirection == direction);
      if (camera.isEmpty) throw StateError('No camera');
      controller = CameraController(
        camera.first,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize().timeout(_startTimeout);
      if (session != _session || _disposed) {
        await controller.dispose();
        return;
      }
      _controller = controller;
      _set(CaptureStatus.live);
    } on Object {
      unawaited(controller?.dispose().catchError((Object _) {}));
      if (session == _session) _set(CaptureStatus.simulated);
    }
  }

  @override
  Future<void> stop() async {
    _session++;
    await _release();
    _set(CaptureStatus.starting);
  }

  Future<void> _release() async {
    final controller = _controller;
    _controller = null;
    _torchOn = false;
    if (controller != null) {
      if (!_disposed) notifyListeners();
      await controller.dispose();
    }
  }

  void _set(CaptureStatus value) {
    if (_disposed) return;
    _status = value;
    notifyListeners();
  }

  @override
  Future<void> toggleTorch() async {
    final controller = _controller;
    if (controller == null) return;
    try {
      await controller.setFlashMode(_torchOn ? FlashMode.off : FlashMode.torch);
      _torchOn = !_torchOn;
      if (!_disposed) notifyListeners();
    } on CameraException {
      _torchOn = false;
    }
  }

  @override
  Future<Uint8List> capture() async {
    final controller = _controller;
    if (controller == null) return _fallback.capture();
    final shot = await controller.takePicture();
    final file = File(shot.path);
    try {
      return await file.readAsBytes();
    } finally {
      if (await file.exists()) await file.delete();
    }
  }

  @override
  Widget buildPreview(BuildContext context) {
    final controller = _controller;
    if (controller == null) {
      return _status == CaptureStatus.starting
          ? const WmSkeletonGroup(
              label: 'Starting camera',
              child: WmSkeleton(height: double.infinity),
            )
          : _fallback.buildPreview(context);
    }
    final size = controller.value.previewSize!;
    return FittedBox(
      fit: BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: size.height,
        height: size.width,
        child: CameraPreview(controller),
      ),
    );
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_release());
    super.dispose();
  }
}

class _SimulatedPreview extends StatelessWidget {
  const _SimulatedPreview({required this.lens});

  final CaptureLens lens;

  @override
  Widget build(BuildContext context) {
    final colors = context.wm.colors;
    return Semantics(
      label: 'Sample preview, no camera available',
      excludeSemantics: true,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(WmSpace.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              WmIcon(
                lens == CaptureLens.front ? WmIcons.face : WmIcons.camera,
                size: 48,
                color: colors.textSecondary,
              ),
              const SizedBox(height: WmSpace.sm),
              Text(
                'Sample preview',
                textAlign: TextAlign.center,
                style: context.wm.text.caption,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
