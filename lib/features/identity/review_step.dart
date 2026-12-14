import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/secure_capture_store.dart';
import '../../widgets/app_page.dart';
import 'capture_thumbnail.dart';
import 'identity_controller.dart';

class ReviewStep extends ConsumerWidget {
  const ReviewStep({super.key, required this.onLeave});

  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(identityControllerProvider);
    final controller = ref.read(identityControllerProvider.notifier);
    final colors = context.wm.colors;
    final document = state.document;
    final selfie = state.selfie;
    return AppPage(
      title: 'Check your photos',
      onBack: state.busy ? null : onLeave,
      bottom: [
        WmButton.primary(
          label: 'Submit',
          loading: state.busy,
          onPressed: state.canSubmit ? controller.submit : null,
        ),
      ],
      children: [
        const WmStepIndicator(step: 3, total: 3, label: 'Review'),
        const SizedBox(height: WmSpace.lg),
        if (document != null)
          _ReviewRow(
            title: state.type.reviewTitle,
            subtitle: 'Saved and encrypted',
            capture: document,
            onRetake: state.busy ? null : controller.retakeDocument,
          ),
        const SizedBox(height: WmSpace.md),
        if (selfie != null)
          _ReviewRow(
            title: 'Selfie check',
            subtitle: 'Liveness passed',
            capture: selfie,
            circular: true,
            onRetake: state.busy ? null : controller.retakeSelfie,
          ),
        const SizedBox(height: WmSpace.lg),
        WmCheckboxRow(
          label:
              'I confirm these photos are of me and agree to Wiremit checking '
              'them to verify my identity.',
          value: state.consent,
          onChanged: state.busy ? null : controller.setConsent,
        ),
        const SizedBox(height: WmSpace.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WmIcon(WmIcons.lock, color: colors.textSecondary),
            const SizedBox(width: WmSpace.md),
            Expanded(
              child: Text(
                'Your photos are encrypted on this phone and deleted once '
                'submitted.',
                style: context.wm.text.caption,
              ),
            ),
          ],
        ),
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

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    required this.title,
    required this.subtitle,
    required this.capture,
    required this.onRetake,
    this.circular = false,
  });

  final String title;
  final String subtitle;
  final CaptureRef capture;
  final VoidCallback? onRetake;
  final bool circular;

  @override
  Widget build(BuildContext context) {
    final large = WmScale.isLarge(context);
    final retake = WmButton.text(
      label: 'Retake',
      semanticLabel: 'Retake $title',
      onPressed: onRetake,
    );
    final size = circular ? const Size(56, 56) : const Size(72, 54);
    return WmSurface(
      padding: const EdgeInsets.symmetric(
        horizontal: WmSpace.lg,
        vertical: WmSpace.sm,
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: circular ? WmRadius.pill : WmRadius.input,
            child: Container(
              width: size.width,
              height: size.height,
              color: context.wm.colors.surfaceMuted,
              child: CaptureThumbnail(
                capture: capture,
                label: title,
                decodeWidth: 240,
              ),
            ),
          ),
          const SizedBox(width: WmSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.wm.text.body),
                Text(subtitle, style: context.wm.text.caption),
                if (large) retake,
              ],
            ),
          ),
          if (!large) retake,
        ],
      ),
    );
  }
}
