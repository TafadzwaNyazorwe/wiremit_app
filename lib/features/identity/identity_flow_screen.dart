import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../widgets/app_page.dart';
import '../../widgets/protected_screen.dart';
import 'document_step.dart';
import 'identity_controller.dart';

class IdentityFlowScreen extends ConsumerWidget {
  const IdentityFlowScreen({super.key});

  Future<void> _leave(BuildContext context, WidgetRef ref) async {
    final navigator = Navigator.of(context);
    if (!ref.read(identityControllerProvider).hasCaptures) {
      navigator.pop();
      return;
    }
    final leave = await showWmSheet<bool>(
      context,
      title: 'Leave identity check?',
      children: (context) => [
        Text(
          'Your photos will be deleted from this phone. '
          'You can start again at any time.',
          style: context.wm.text.body,
        ),
        const SizedBox(height: WmSpace.xl),
        WmButton.primary(
          label: 'Keep going',
          onPressed: () => Navigator.of(context).pop(false),
        ),
        const SizedBox(height: WmSpace.sm),
        Center(
          child: WmButton.text(
            label: 'Leave and delete photos',
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ),
      ],
    );
    if (leave == true) navigator.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final step = ref.watch(identityControllerProvider.select((s) => s.step));
    final captured = ref.watch(
      identityControllerProvider.select((s) => s.hasCaptures),
    );
    void leave() => _leave(context, ref);
    return ProtectedScreen(
      child: PopScope(
        canPop: !captured,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) leave();
        },
        child: ColoredBox(
          color: context.wm.colors.background,
          child: AnimatedSwitcher(
            duration: WmMotion.of(context),
            switchInCurve: WmMotion.curve,
            child: switch (step) {
              IdentityStep.document => DocumentStep(onLeave: leave),
              _ => _NextStep(onLeave: leave),
            },
          ),
        ),
      ),
    );
  }
}

class _NextStep extends StatelessWidget {
  const _NextStep({required this.onLeave});

  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Selfie check',
    onClose: onLeave,
    centered: true,
    children: const [
      WmMessage(
        icon: WmIcons.face,
        title: 'Document saved',
        body: 'The selfie check is built in the next stage.',
      ),
    ],
  );
}
