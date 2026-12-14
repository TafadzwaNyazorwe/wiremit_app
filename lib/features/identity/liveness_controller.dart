import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/debug_settings.dart';
import 'liveness_engine.dart';

final livenessRandomProvider = Provider<Random>((ref) => Random());

class LivenessController extends AutoDisposeNotifier<LivenessState> {
  static const _frame = Duration(milliseconds: 50);
  static const _debugFailureIndex = 1;

  late LivenessEngine _engine;
  Timer? _timer;

  @override
  LivenessState build() {
    ref.onDispose(() => _timer?.cancel());
    _engine = _createEngine(false);
    return _engine.state;
  }

  void start({required bool extraTime}) {
    _engine = _createEngine(extraTime);
    state = _engine.state;
    resume();
  }

  void pause() => _timer?.cancel();

  void resume() {
    _timer?.cancel();
    if (_engine.state.phase != LivenessPhase.running) return;
    _engine.restartCheck();
    state = _engine.state;
    _timer = Timer.periodic(_frame, (timer) {
      final next = _engine.advance(_frame);
      if (next.phase != LivenessPhase.running) timer.cancel();
      if (!identical(next, state)) state = next;
    });
  }

  LivenessEngine _createEngine(bool extraTime) {
    final debug = ref.read(debugSettingsProvider).liveness;
    return LivenessEngine(
      checks: LivenessCheck.sequence(ref.read(livenessRandomProvider)),
      settle: extraTime
          ? const Duration(milliseconds: 3500)
          : const Duration(milliseconds: 900),
      timeout: extraTime
          ? const Duration(seconds: 30)
          : const Duration(seconds: 10),
      signalFor: (index) => switch (debug) {
        LivenessDebug.fail when index == _debugFailureIndex =>
          PoseSignal.rejected,
        LivenessDebug.timeout when index == _debugFailureIndex =>
          PoseSignal.absent,
        _ => PoseSignal.held,
      },
    );
  }
}

final livenessControllerProvider =
    AutoDisposeNotifierProvider<LivenessController, LivenessState>(
      LivenessController.new,
    );
