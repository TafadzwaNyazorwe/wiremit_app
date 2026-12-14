import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/capture_device.dart';
import '../../widgets/app_page.dart';
import 'camera_gate.dart';
import 'identity_controller.dart';
import 'liveness_controller.dart';
import 'liveness_engine.dart';

class LivenessStep extends StatelessWidget {
  const LivenessStep({super.key, required this.onLeave});

  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) => CameraGate(
    lens: CaptureLens.front,
    reason:
        'A short selfie check shows that you are a real person and that '
        'the document is yours.',
    builder: (context, device, notice) => device == null
        ? AppPage(
            title: 'Selfie check',
            onClose: onLeave,
            children: [const _LivenessStepHeader(), notice!],
          )
        : _LivenessSession(device: device, onLeave: onLeave),
  );
}

class _LivenessStepHeader extends StatelessWidget {
  const _LivenessStepHeader();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(bottom: WmSpace.lg),
    child: WmStepIndicator(step: 2, total: 3, label: 'Liveness'),
  );
}

class _LivenessSession extends ConsumerStatefulWidget {
  const _LivenessSession({required this.device, required this.onLeave});

  final CaptureDevice device;
  final VoidCallback onLeave;

  @override
  ConsumerState<_LivenessSession> createState() => _LivenessSessionState();
}

class _LivenessSessionState extends ConsumerState<_LivenessSession> {
  late final AppLifecycleListener _lifecycle;
  Future<Uint8List>? _selfie;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () {
        if (_started) ref.read(livenessControllerProvider.notifier).pause();
      },
      onResume: () {
        if (_started) ref.read(livenessControllerProvider.notifier).resume();
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _start() {
    setState(() => _started = true);
    ref
        .read(livenessControllerProvider.notifier)
        .start(extraTime: MediaQuery.accessibleNavigationOf(context));
    _announce(ref.read(livenessControllerProvider).current.prompt);
  }

  void _announce(String message) {
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        message,
        TextDirection.ltr,
      ),
    );
  }

  void _onChanged(LivenessState? previous, LivenessState next) {
    if (!_started || previous == null) return;
    if (next.index > previous.index) {
      if (previous.current == LivenessCheck.lookStraight) {
        _selfie = widget.device.capture()..ignore();
      }
      HapticFeedback.mediumImpact();
      if (next.phase == LivenessPhase.running) {
        _announce('${previous.current.label} done. ${next.current.prompt}');
      }
    }
    if (next.phase == previous.phase) return;
    final identity = ref.read(identityControllerProvider.notifier);
    switch (next.phase) {
      case LivenessPhase.running:
        return;
      case LivenessPhase.passed:
        _announce('Selfie check passed');
        unawaited(identity.livenessPassed(_selfie));
      case LivenessPhase.failed:
        HapticFeedback.heavyImpact();
        identity.livenessFailed(LivenessFailure.notRecognised);
      case LivenessPhase.timedOut:
        HapticFeedback.heavyImpact();
        identity.livenessFailed(LivenessFailure.timedOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(livenessControllerProvider, _onChanged);
    final text = context.wm.text;
    final summary = ref.watch(
      livenessControllerProvider.select((s) => (s.index, s.phase, s.checks)),
    );
    final (index, phase, checks) = summary;
    final passed = phase == LivenessPhase.passed;
    final prompt = !_started
        ? 'Fit your face in the oval'
        : passed
        ? 'All done'
        : checks[index].prompt;
    final ready = widget.device.status != CaptureStatus.starting;
    return AppPage(
      title: 'Selfie check',
      onClose: widget.onLeave,
      bottom: [
        if (!_started)
          WmButton.primary(
            label: 'Start check',
            onPressed: ready ? _start : null,
          ),
      ],
      children: [
        const _LivenessStepHeader(),
        Center(
          child: Consumer(
            builder: (context, ref, child) {
              final reduced = WmMotion.reduced(context);
              final progress = ref.watch(
                livenessControllerProvider.select(
                  (s) => reduced ? s.index / s.checks.length : s.progress,
                ),
              );
              return WmFaceFrame(
                width: MediaQuery.sizeOf(context).height < 720 ? 180 : 220,
                progress: _started ? progress : 0,
                child: child!,
              );
            },
            child: widget.device.buildPreview(context),
          ),
        ),
        const SizedBox(height: WmSpace.xl),
        Text(prompt, textAlign: TextAlign.center, style: text.title),
        const SizedBox(height: WmSpace.xs),
        Text(
          'Good light, no glasses or hat',
          textAlign: TextAlign.center,
          style: text.caption,
        ),
        const SizedBox(height: WmSpace.lg),
        if (_started)
          Wrap(
            alignment: WrapAlignment.center,
            spacing: WmSpace.sm,
            runSpacing: WmSpace.sm,
            children: [
              for (final (i, check) in checks.indexed)
                WmStatusChip(
                  label: check.label,
                  tone: i < index
                      ? WmTone.success
                      : i == index
                      ? WmTone.accent
                      : WmTone.neutral,
                  icon: i < index ? WmIcons.check : null,
                  semanticLabel:
                      '${check.label}, ${i < index
                          ? 'done'
                          : i == index
                          ? 'now'
                          : 'to do'}',
                ),
            ],
          )
        else
          Text(
            'You will follow ${checks.length} short prompts. '
            'It takes under a minute.',
            textAlign: TextAlign.center,
            style: text.body,
          ),
      ],
    );
  }
}

class LivenessFailedStep extends ConsumerWidget {
  const LivenessFailedStep({super.key, required this.onLeave});

  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final failure = ref.watch(
      identityControllerProvider.select((s) => s.livenessFailure),
    );
    final (title, body) = switch (failure) {
      LivenessFailure.timedOut => (
        'That took a little long',
        'Nothing is wrong with your account. '
            'Move with each prompt and hold until it ticks.',
      ),
      LivenessFailure.camera => (
        'The camera did not respond',
        'We could not save your selfie. Close other camera apps and try again.',
      ),
      _ => (
        'We could not see you clearly',
        'This does not affect your account. '
            'A few small changes usually fix it.',
      ),
    };
    return AppPage(
      title: 'Selfie check',
      onClose: onLeave,
      bottom: [
        WmButton.primary(
          label: 'Try again',
          onPressed: ref
              .read(identityControllerProvider.notifier)
              .retryLiveness,
        ),
        WmButton.text(label: 'Do this later', onPressed: onLeave),
      ],
      children: [
        const _LivenessStepHeader(),
        const SizedBox(height: WmSpace.lg),
        Semantics(
          liveRegion: true,
          child: WmMessage(
            icon: WmIcons.face,
            tone: WmTone.warning,
            title: title,
            body: body,
          ),
        ),
        const SizedBox(height: WmSpace.xl),
        const WmSurface(
          child: Column(
            children: [
              WmListRow(
                title: 'Face a window or lamp',
                subtitle: 'Light behind you hides your face',
                leading: WmIcon(WmIcons.flash),
              ),
              WmListRow(
                title: 'Take off glasses and hats',
                subtitle: 'We need to see your whole face',
                leading: WmIcon(WmIcons.user),
              ),
              WmListRow(
                title: 'Hold the phone at eye level',
                subtitle: 'Keep your face inside the oval',
                leading: WmIcon(WmIcons.camera),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
