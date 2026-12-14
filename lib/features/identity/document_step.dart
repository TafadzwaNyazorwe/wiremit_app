import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/capture_device.dart';
import '../../domain/models.dart';
import '../../widgets/app_page.dart';
import 'camera_gate.dart';
import 'capture_thumbnail.dart';
import 'identity_controller.dart';

class DocumentStep extends ConsumerWidget {
  const DocumentStep({super.key, required this.onLeave});

  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final captured = ref.watch(
      identityControllerProvider.select((s) => s.document != null),
    );
    if (captured) return _CapturedDocument(onLeave: onLeave);
    return CameraGate(
      lens: CaptureLens.back,
      reason:
          'We use it only to photograph your document. '
          'You can upload a file instead.',
      builder: (context, device, notice) =>
          _CaptureDocument(device: device, notice: notice, onLeave: onLeave),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final type = ref.watch(identityControllerProvider.select((s) => s.type));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const WmStepIndicator(step: 1, total: 3, label: 'Identity document'),
        const SizedBox(height: WmSpace.lg),
        WmSegmentedControl(
          semanticLabel: 'Document type',
          options: {for (final t in DocumentType.values) t: t.label},
          selected: type,
          onChanged: ref.read(identityControllerProvider.notifier).selectType,
        ),
        const SizedBox(height: WmSpace.md),
      ],
    );
  }
}

class _CaptureDocument extends ConsumerWidget {
  const _CaptureDocument({
    required this.device,
    required this.notice,
    required this.onLeave,
  });

  final CaptureDevice? device;
  final Widget? notice;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(identityControllerProvider);
    final controller = ref.read(identityControllerProvider.notifier);
    final text = context.wm.text;
    final device = this.device;
    final upload = WmButton.text(
      label: 'Upload a file',
      onPressed: state.busy ? null : controller.uploadDocument,
    );
    return AppPage(
      title: 'Verify identity',
      onBack: onLeave,
      bottom: [
        if (device == null)
          upload
        else
          _CaptureControls(
            device: device,
            upload: upload,
            busy: state.busy,
            onCapture: () => controller.captureDocument(device.capture),
          ),
      ],
      children: [
        const _Header(),
        if (device == null)
          notice!
        else ...[
          WmDocumentFrame(child: device.buildPreview(context)),
          const SizedBox(height: WmSpace.lg),
          Text(
            state.type.framingHint,
            textAlign: TextAlign.center,
            style: text.body,
          ),
          const SizedBox(height: WmSpace.md),
          const Wrap(
            alignment: WrapAlignment.center,
            spacing: WmSpace.sm,
            runSpacing: WmSpace.sm,
            children: [
              WmStatusChip(label: 'No glare', tone: WmTone.neutral),
              WmStatusChip(label: 'All corners visible', tone: WmTone.neutral),
              WmStatusChip(label: 'In focus', tone: WmTone.neutral),
            ],
          ),
        ],
        if (state.error != null) ...[
          const SizedBox(height: WmSpace.lg),
          Semantics(
            liveRegion: true,
            child: WmBanner(
              icon: WmIcons.alert,
              tone: WmTone.error,
              message: state.error!,
            ),
          ),
        ],
      ],
    );
  }
}

class _CaptureControls extends StatelessWidget {
  const _CaptureControls({
    required this.device,
    required this.upload,
    required this.busy,
    required this.onCapture,
  });

  final CaptureDevice device;
  final Widget upload;
  final bool busy;
  final VoidCallback onCapture;

  @override
  Widget build(BuildContext context) {
    final ready = device.status != CaptureStatus.starting && !busy;
    return Row(
      children: [
        Expanded(child: Center(child: upload)),
        WmShutterButton(
          label: busy ? 'Saving photo' : 'Take photo',
          onPressed: ready ? onCapture : null,
        ),
        Expanded(
          child: Center(
            child: device.status == CaptureStatus.live
                ? WmIconButton(
                    icon: WmIcons.flash,
                    label: device.torchOn ? 'Turn light off' : 'Turn light on',
                    color: device.torchOn ? context.wm.colors.primaryInk : null,
                    onPressed: device.toggleTorch,
                  )
                : const SizedBox(width: WmSize.touch),
          ),
        ),
      ],
    );
  }
}

class _CapturedDocument extends ConsumerWidget {
  const _CapturedDocument({required this.onLeave});

  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(identityControllerProvider);
    final controller = ref.read(identityControllerProvider.notifier);
    final text = context.wm.text;
    final document = state.document;
    return AppPage(
      title: 'Verify identity',
      onBack: onLeave,
      bottom: [
        WmButton.primary(
          label: 'Use this photo',
          onPressed: controller.acceptDocument,
        ),
        WmButton.secondary(
          label: 'Retake',
          onPressed: controller.discardDocument,
        ),
      ],
      children: [
        const WmStepIndicator(step: 1, total: 3, label: 'Identity document'),
        const SizedBox(height: WmSpace.lg),
        if (document != null)
          WmDocumentFrame(
            captured: true,
            child: CaptureThumbnail(
              capture: document,
              label: state.type.reviewTitle,
            ),
          ),
        const SizedBox(height: WmSpace.lg),
        Semantics(
          liveRegion: true,
          child: Text(
            'Can you read every word?',
            textAlign: TextAlign.center,
            style: text.heading,
          ),
        ),
        const SizedBox(height: WmSpace.xs),
        Text(
          'We cannot check a photo that is blurry or cut off.',
          textAlign: TextAlign.center,
          style: text.caption,
        ),
      ],
    );
  }
}
