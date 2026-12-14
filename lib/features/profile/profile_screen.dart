import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/navigation.dart';
import '../../app/preferences.dart';
import '../../core/formatters.dart';
import '../../domain/models.dart';
import '../../widgets/status_labels.dart';
import '../dashboard/dashboard_controller.dart';
import '../gallery/gallery_screen.dart';
import '../identity/identity_flow_screen.dart';
import 'debug_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(preferencesProvider);
    final customer = ref.watch(
      dashboardProvider.select((s) => s.data?.customer),
    );
    final canVerify = preferences.identity == IdentityStatus.notStarted;
    return ListView(
      padding: const EdgeInsets.only(bottom: WmSpace.xl),
      children: [
        const WmAppBar(title: 'Profile'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: WmSpace.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (customer != null)
                WmListRow(
                  title: customer.fullName,
                  subtitle: customer.maskedPhone,
                  leading: WmAvatar(
                    initials: Formatters.initials(customer.fullName),
                  ),
                ),
              WmListRow(
                title: 'Identity',
                leading: const WmIcon(WmIcons.shield),
                trailing: IdentityStatusChip(preferences.identity),
                showChevron: canVerify,
                onTap: canVerify
                    ? () => pushPage<void>(context, const IdentityFlowScreen())
                    : null,
              ),
              const SizedBox(height: WmSpace.lg),
              const WmSectionHeader(title: 'Appearance'),
              WmSegmentedControl(
                semanticLabel: 'Appearance',
                options: const {
                  ThemeMode.system: 'System',
                  ThemeMode.light: 'Light',
                  ThemeMode.dark: 'Dark',
                },
                selected: preferences.themeMode,
                onChanged: ref.read(preferencesProvider.notifier).setThemeMode,
              ),
              const SizedBox(height: WmSpace.xl),
              const WmSectionHeader(title: 'For reviewers'),
              WmListRow(
                title: 'Component gallery',
                leading: const WmIcon(WmIcons.grid),
                showChevron: true,
                onTap: () => pushPage<void>(context, const GalleryScreen()),
              ),
              WmListRow(
                title: 'Debug switches',
                leading: const WmIcon(WmIcons.tools),
                showChevron: true,
                onTap: () => pushPage<void>(context, const DebugScreen()),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
