import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum LivenessDebug {
  pass('Pass'),
  fail('Fail'),
  timeout('Time out');

  const LivenessDebug(this.label);

  final String label;
}

@immutable
class DebugSettings {
  const DebugSettings({
    this.dashboardFails = false,
    this.emptyActivity = false,
    this.cardNotEligible = false,
    this.liveness = LivenessDebug.pass,
    this.submissionFails = false,
    this.simulateCamera = false,
    this.allowScreenshots = false,
  });

  final bool dashboardFails;
  final bool emptyActivity;
  final bool cardNotEligible;
  final LivenessDebug liveness;
  final bool submissionFails;
  final bool simulateCamera;
  final bool allowScreenshots;

  DebugSettings copyWith({
    bool? dashboardFails,
    bool? emptyActivity,
    bool? cardNotEligible,
    LivenessDebug? liveness,
    bool? submissionFails,
    bool? simulateCamera,
    bool? allowScreenshots,
  }) => DebugSettings(
    dashboardFails: dashboardFails ?? this.dashboardFails,
    emptyActivity: emptyActivity ?? this.emptyActivity,
    cardNotEligible: cardNotEligible ?? this.cardNotEligible,
    liveness: liveness ?? this.liveness,
    submissionFails: submissionFails ?? this.submissionFails,
    simulateCamera: simulateCamera ?? this.simulateCamera,
    allowScreenshots: allowScreenshots ?? this.allowScreenshots,
  );
}

class DebugSettingsController extends Notifier<DebugSettings> {
  DebugSettingsController([this._initial = const DebugSettings()]);

  final DebugSettings _initial;

  @override
  DebugSettings build() => _initial;

  void update(DebugSettings Function(DebugSettings current) change) =>
      state = change(state);

  void reset() => state = const DebugSettings();
}

final debugSettingsProvider =
    NotifierProvider<DebugSettingsController, DebugSettings>(
      DebugSettingsController.new,
    );
