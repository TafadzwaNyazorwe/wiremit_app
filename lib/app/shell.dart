import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../features/activity/activity_screen.dart';
import '../features/card/card_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/profile/profile_screen.dart';

enum ShellTab {
  home('Home', WmIcons.home),
  cards('Cards', WmIcons.card),
  activity('Activity', WmIcons.activity),
  profile('Profile', WmIcons.user);

  const ShellTab(this.label, this.icon);

  final String label;
  final WmIcons icon;
}

final shellTabProvider = StateProvider<ShellTab>((ref) => ShellTab.home);

class Shell extends ConsumerWidget {
  const Shell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(shellTabProvider);
    return PopScope(
      canPop: tab == ShellTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) ref.read(shellTabProvider.notifier).state = ShellTab.home;
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: switch (tab) {
            ShellTab.home => const DashboardScreen(),
            ShellTab.cards => const CardScreen(),
            ShellTab.activity => const ActivityScreen(),
            ShellTab.profile => const ProfileScreen(),
          },
        ),
        bottomNavigationBar: _NavBar(
          selected: tab,
          onSelected: (value) =>
              ref.read(shellTabProvider.notifier).state = value,
        ),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.selected, required this.onSelected});

  final ShellTab selected;
  final ValueChanged<ShellTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.wm.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (final tab in ShellTab.values)
              Expanded(
                child: Semantics(
                  selected: tab == selected,
                  child: WmPressable(
                    semanticLabel: tab.label,
                    borderRadius: WmRadius.input,
                    onPressed: () => onSelected(tab),
                    builder: (context, pressed) {
                      final ink = tab == selected
                          ? colors.primaryInk
                          : colors.textSecondary;
                      return Container(
                        constraints: const BoxConstraints(minHeight: 64),
                        padding: const EdgeInsets.symmetric(
                          vertical: WmSpace.sm,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            WmIcon(tab.icon, color: ink),
                            const SizedBox(height: WmSpace.xs),
                            Text(
                              tab.label,
                              textScaler: MediaQuery.textScalerOf(
                                context,
                              ).clamp(maxScaleFactor: 1.3),
                              style: context.wm.text.caption.copyWith(
                                color: ink,
                                fontWeight: tab == selected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
