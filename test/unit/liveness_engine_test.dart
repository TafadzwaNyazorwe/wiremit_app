import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/features/identity/liveness_engine.dart';

const _step = Duration(milliseconds: 100);
const _checks = [LivenessCheck.lookStraight, LivenessCheck.blink];

LivenessEngine _engine(PoseSignal Function(int index) signal) => LivenessEngine(
  checks: _checks,
  signalFor: signal,
  settle: const Duration(milliseconds: 500),
  hold: const Duration(seconds: 1),
  timeout: const Duration(seconds: 5),
);

void _run(LivenessEngine engine, Duration duration) {
  for (var t = Duration.zero; t < duration; t += _step) {
    engine.advance(_step);
  }
}

void main() {
  test('passes after every pose is held', () {
    final engine = _engine((_) => PoseSignal.held);
    _run(engine, const Duration(milliseconds: 1500));
    expect(engine.state.index, 1);
    expect(engine.state.phase, LivenessPhase.running);
    _run(engine, const Duration(milliseconds: 1500));
    expect(engine.state.phase, LivenessPhase.passed);
    expect(engine.state.progress, 1);
  });

  test('nothing counts during the settle time', () {
    final engine = _engine((_) => PoseSignal.rejected);
    _run(engine, const Duration(milliseconds: 500));
    expect(engine.state.phase, LivenessPhase.running);
    expect(engine.state.hold, 0);
  });

  test('fails on the rejected check and stays failed', () {
    final engine = _engine(
      (index) => index == 1 ? PoseSignal.rejected : PoseSignal.held,
    );
    _run(engine, const Duration(seconds: 10));
    expect(engine.state.phase, LivenessPhase.failed);
    expect(engine.state.current, LivenessCheck.blink);
  });

  test('times out when the pose never comes', () {
    final engine = _engine((_) => PoseSignal.absent);
    _run(engine, const Duration(milliseconds: 4900));
    expect(engine.state.phase, LivenessPhase.running);
    _run(engine, _step);
    expect(engine.state.phase, LivenessPhase.timedOut);
  });

  test('losing the pose resets the hold', () {
    var signal = PoseSignal.held;
    final engine = _engine((_) => signal);
    _run(engine, const Duration(seconds: 1));
    expect(engine.state.hold, greaterThan(0));
    signal = PoseSignal.absent;
    _run(engine, _step);
    expect(engine.state.hold, 0);
  });

  test('restarting a check keeps the ones already done', () {
    final engine = _engine((_) => PoseSignal.held);
    _run(engine, const Duration(milliseconds: 2400));
    engine.restartCheck();
    expect(engine.state.index, 1);
    expect(engine.state.hold, 0);
  });

  test('sequences are random, unique and always include looking straight', () {
    final seen = <String>{};
    for (var seed = 0; seed < 50; seed++) {
      final sequence = LivenessCheck.sequence(Random(seed));
      expect(sequence, hasLength(LivenessCheck.perSession));
      expect(sequence.toSet(), hasLength(LivenessCheck.perSession));
      expect(sequence, contains(LivenessCheck.lookStraight));
      seen.add(sequence.join());
    }
    expect(seen.length, greaterThan(10));
  });
}
