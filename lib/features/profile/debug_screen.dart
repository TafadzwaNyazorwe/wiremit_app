import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/debug_settings.dart';
import '../../app/preferences.dart';
import '../../domain/models.dart';
import '../../widgets/app_page.dart';

class DebugScreen extends ConsumerWidget {
  const DebugScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(debugSettingsProvider);
    final update = ref.read(debugSettingsProvider.notifier).update;
    final preferences = ref.watch(preferencesProvider);
    final store = ref.read(preferencesProvider.notifier);
    return AppPage(
      title: 'Debug switches',
      onBack: () => Navigator.of(context).pop(),
      bottom: [
        WmButton.secondary(
          label: 'Reset demo',
          onPressed: () {
            ref.read(debugSettingsProvider.notifier).reset();
            store
              ..setIdentity(IdentityStatus.notStarted)
              ..setWallet(WalletStatus.notAdded);
          },
        ),
      ],
      children: [
        const WmSectionHeader(title: 'Dashboard'),
        WmSwitchRow(
          label: 'Dashboard fails to load',
          value: settings.dashboardFails,
          onChanged: (v) => update((s) => s.copyWith(dashboardFails: v)),
        ),
        WmSwitchRow(
          label: 'No activity',
          value: settings.emptyActivity,
          onChanged: (v) => update((s) => s.copyWith(emptyActivity: v)),
        ),
        const SizedBox(height: WmSpace.lg),
        const WmSectionHeader(title: 'Wallet'),
        WmSwitchRow(
          label: 'Card not eligible',
          value: settings.cardNotEligible,
          onChanged: (v) => update((s) => s.copyWith(cardNotEligible: v)),
        ),
        const SizedBox(height: WmSpace.lg),
        const WmSectionHeader(title: 'Liveness result'),
        WmSegmentedControl(
          semanticLabel: 'Liveness result',
          options: {for (final l in LivenessDebug.values) l: l.label},
          selected: settings.liveness,
          onChanged: (v) => update((s) => s.copyWith(liveness: v)),
        ),
        const SizedBox(height: WmSpace.lg),
        const WmSectionHeader(title: 'Identity status'),
        WmSegmentedControl(
          semanticLabel: 'Identity status',
          options: const {
            IdentityStatus.notStarted: 'Not started',
            IdentityStatus.inReview: 'In review',
            IdentityStatus.verified: 'Verified',
          },
          selected: preferences.identity,
          onChanged: store.setIdentity,
        ),
        WmSwitchRow(
          label: 'Submission fails',
          value: settings.submissionFails,
          onChanged: (v) => update((s) => s.copyWith(submissionFails: v)),
        ),
        const SizedBox(height: WmSpace.lg),
        const WmSectionHeader(title: 'Device'),
        WmSwitchRow(
          label: 'Simulate camera',
          value: settings.simulateCamera,
          onChanged: (v) => update((s) => s.copyWith(simulateCamera: v)),
        ),
        WmSwitchRow(
          label: 'Allow screenshots on private screens',
          value: settings.allowScreenshots,
          onChanged: (v) => update((s) => s.copyWith(allowScreenshots: v)),
        ),
      ],
    );
  }
}
