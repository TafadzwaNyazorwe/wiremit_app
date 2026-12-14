import 'dart:math';

import 'package:flutter/foundation.dart';

enum LivenessCheck {
  lookStraight('Look straight', 'Look straight at the camera'),
  blink('Blink', 'Blink slowly'),
  turnLeft('Turn left', 'Turn your head slowly to the left'),
  turnRight('Turn right', 'Turn your head slowly to the right'),
  smile('Smile', 'Give us a smile');

  const LivenessCheck(this.label, this.prompt);

  final String label;
  final String prompt;

  static const perSession = 4;

  static List<LivenessCheck> sequence(Random random) {
    final others = values.where((check) => check != lookStraight).toList()
      ..shuffle(random);
    return [lookStraight, ...others.take(perSession - 1)]..shuffle(random);
  }
}

enum LivenessPhase { running, passed, failed, timedOut }

enum PoseSignal { held, absent, rejected }

@immutable
class LivenessState {
  const LivenessState({
    required this.checks,
    this.index = 0,
    this.hold = 0,
    this.phase = LivenessPhase.running,
  });

  final List<LivenessCheck> checks;
  final int index;
  final double hold;
  final LivenessPhase phase;

  LivenessCheck get current => checks[min(index, checks.length - 1)];

  int get completed => index;

  double get progress => (index + hold) / checks.length;
}

class LivenessEngine {
  LivenessEngine({
    required List<LivenessCheck> checks,
    required this.signalFor,
    this.settle = const Duration(milliseconds: 900),
    this.hold = const Duration(milliseconds: 1600),
    this.timeout = const Duration(seconds: 10),
  }) : _state = LivenessState(checks: List.unmodifiable(checks));

  final PoseSignal Function(int index) signalFor;
  final Duration settle;
  final Duration hold;
  final Duration timeout;

  LivenessState _state;
  Duration _elapsed = Duration.zero;
  Duration _held = Duration.zero;

  LivenessState get state => _state;

  LivenessState advance(Duration delta) {
    if (_state.phase != LivenessPhase.running) return _state;
    _elapsed += delta;
    if (_elapsed <= settle) return _state;
    switch (signalFor(_state.index)) {
      case PoseSignal.rejected:
        return _state = _with(phase: LivenessPhase.failed);
      case PoseSignal.absent:
        _held = Duration.zero;
      case PoseSignal.held:
        _held += delta;
    }
    if (_held >= hold) return _state = _next();
    if (_elapsed >= timeout) {
      return _state = _with(phase: LivenessPhase.timedOut);
    }
    return _state = _with(hold: _held.inMicroseconds / hold.inMicroseconds);
  }

  void restartCheck() {
    _elapsed = Duration.zero;
    _held = Duration.zero;
    _state = _with(hold: 0);
  }

  LivenessState _next() {
    _elapsed = Duration.zero;
    _held = Duration.zero;
    final index = _state.index + 1;
    return LivenessState(
      checks: _state.checks,
      index: index,
      phase: index == _state.checks.length
          ? LivenessPhase.passed
          : LivenessPhase.running,
    );
  }

  LivenessState _with({double? hold, LivenessPhase? phase}) => LivenessState(
    checks: _state.checks,
    index: _state.index,
    hold: hold ?? _state.hold,
    phase: phase ?? _state.phase,
  );
}
