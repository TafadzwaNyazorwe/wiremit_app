import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/navigation.dart';
import '../../app/preferences.dart';
import '../../app/providers.dart';
import '../../app/shell.dart';
import '../../core/formatters.dart';
import '../../domain/models.dart';
import '../../widgets/status_labels.dart';
import '../activity/activity_controller.dart';
import '../activity/activity_row.dart';
import '../card/card_screen.dart';
import '../identity/identity_flow_screen.dart';
import 'dashboard_controller.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardProvider);
    final controller = ref.read(dashboardProvider.notifier);
    final data = state.data;
    return RefreshIndicator(
      color: context.wm.colors.primaryInk,
      backgroundColor: context.wm.colors.surface,
      onRefresh: controller.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          WmSpace.screen,
          WmSpace.sm,
          WmSpace.screen,
          WmSpace.xl,
        ),
        children: [
          if (data != null)
            _Content(
              data: data,
              stale: state.failed,
              onRetry: controller.refresh,
            )
          else if (state.failed)
            Padding(
              padding: const EdgeInsets.only(top: WmSpace.xxl * 3),
              child: WmMessage(
                icon: WmIcons.alert,
                tone: WmTone.error,
                title: 'We could not load your account',
                body: 'Your money is safe. Check your connection.',
                actions: [
                  WmButton.primary(
                    label: 'Try again',
                    onPressed: controller.refresh,
                  ),
                ],
              ),
            )
          else
            const _DashboardSkeleton(),
        ],
      ),
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content({
    required this.data,
    required this.stale,
    required this.onRetry,
  });

  final Dashboard data;
  final bool stale;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    final wallet = ref.watch(preferencesProvider.select((p) => p.wallet));
    final walletName = ref.watch(walletPlatformProvider).name;
    void openCard() => pushPage<void>(context, const CardScreen(pushed: true));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Greeting(customer: data.customer, now: now),
        const SizedBox(height: WmSpace.lg),
        if (stale) ...[
          WmBanner(
            icon: WmIcons.alert,
            tone: WmTone.error,
            message: 'Could not refresh. These figures may be old.',
            action: WmButton.text(label: 'Retry', onPressed: onRetry),
          ),
          const SizedBox(height: WmSpace.md),
        ],
        _BalanceCard(balance: data.balance, stale: stale),
        const SizedBox(height: WmSpace.md),
        const _IdentityBanner(),
        const SizedBox(height: WmSpace.sm),
        WmSectionHeader(
          title: 'Your card',
          action: WmButton.text(
            label: 'Manage',
            semanticLabel: 'Manage card',
            onPressed: openCard,
          ),
        ),
        WmCardTile(
          title: data.card.product,
          subtitle: Formatters.shortMasked(data.card.last4),
          status: WalletStatusChip(status: wallet, walletName: walletName),
          onTap: openCard,
        ),
        const SizedBox(height: WmSpace.sm),
        WmSectionHeader(
          title: 'Recent activity',
          action: data.recentActivity.isEmpty
              ? null
              : WmButton.text(
                  label: 'See all',
                  semanticLabel: 'See all activity',
                  onPressed: () => ref.read(shellTabProvider.notifier).state =
                      ShellTab.activity,
                ),
        ),
        if (data.recentActivity.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: WmSpace.lg),
            child: WmMessage(
              icon: WmIcons.activity,
              title: 'Nothing here yet',
              body: 'Payments you send and receive show up here.',
            ),
          )
        else
          for (final item in data.recentActivity)
            ActivityRow(ActivityRowData.from(item, now, includeDay: true)),
      ],
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.customer, required this.now});

  final Customer customer;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final text = context.wm.text;
    return Row(
      children: [
        WmAvatar(initials: Formatters.initials(customer.fullName)),
        const SizedBox(width: WmSpace.md),
        Expanded(
          child: MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(Formatters.greeting(now), style: text.caption),
                Text(customer.firstName, style: text.heading),
              ],
            ),
          ),
        ),
        WmIconButton(
          icon: WmIcons.bell,
          label: 'Notifications',
          onPressed: () => showWmSheet<void>(
            context,
            title: 'Notifications',
            children: (context) => const [
              SizedBox(height: WmSpace.lg),
              WmMessage(
                icon: WmIcons.bell,
                title: 'You are all caught up',
                body: 'Updates about your card and identity show up here.',
              ),
              SizedBox(height: WmSpace.lg),
            ],
          ),
        ),
      ],
    );
  }
}

class _BalanceCard extends ConsumerWidget {
  const _BalanceCard({required this.balance, required this.stale});

  final Money balance;
  final bool stale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.wm.text;
    final colors = context.wm.colors;
    final hidden = ref.watch(
      preferencesProvider.select((p) => p.balanceHidden),
    );
    final label = text.caption.copyWith(color: colors.textPrimary);
    return WmSurface(
      color: colors.primarySoft,
      padding: const EdgeInsets.fromLTRB(
        WmSpace.lg,
        WmSpace.sm,
        WmSpace.sm,
        WmSpace.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Available balance', style: label)),
              WmIconButton(
                icon: hidden ? WmIcons.eyeOff : WmIcons.eye,
                label: hidden ? 'Show balance' : 'Hide balance',
                onPressed: ref.read(preferencesProvider.notifier).toggleBalance,
              ),
            ],
          ),
          WmAmount(
            hidden
                ? Formatters.hiddenMoney(balance)
                : Formatters.money(balance),
            semanticLabel: hidden ? 'Balance hidden' : null,
            style: text.display,
          ),
          const SizedBox(height: WmSpace.xs),
          Text(stale ? 'Not up to date' : 'Updated just now', style: label),
        ],
      ),
    );
  }
}

class _IdentityBanner extends ConsumerWidget {
  const _IdentityBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(preferencesProvider.select((p) => p.identity))) {
      IdentityStatus.notStarted => WmBanner(
        icon: WmIcons.shield,
        tone: WmTone.neutral,
        message: 'Verify your identity to raise your card limits',
        action: WmButton.text(
          label: 'Start',
          semanticLabel: 'Start identity check',
          onPressed: () => pushPage<void>(context, const IdentityFlowScreen()),
        ),
      ),
      IdentityStatus.inReview => const WmBanner(
        icon: WmIcons.clock,
        tone: WmTone.warning,
        message: 'We are checking your identity',
        action: IdentityStatusChip(IdentityStatus.inReview),
      ),
      IdentityStatus.verified => const WmBanner(
        icon: WmIcons.shield,
        tone: WmTone.success,
        message: 'Your identity is verified',
        action: IdentityStatusChip(IdentityStatus.verified),
      ),
    };
  }
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) => WmSkeletonGroup(
    label: 'Loading your account',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            WmSkeleton.circle(),
            SizedBox(width: WmSpace.md),
            WmSkeleton(width: 120, height: 32),
          ],
        ),
        const SizedBox(height: WmSpace.xl),
        const WmSkeleton(height: 138, radius: WmRadius.card),
        const SizedBox(height: WmSpace.md),
        const WmSkeleton(height: 64, radius: WmRadius.card),
        const SizedBox(height: WmSpace.xl),
        const WmSkeleton(width: 96, height: 20),
        const SizedBox(height: WmSpace.lg),
        const WmSkeleton(height: 74, radius: WmRadius.card),
        const SizedBox(height: WmSpace.xl),
        const WmSkeleton(width: 140, height: 20),
        const SizedBox(height: WmSpace.sm),
        for (var i = 0; i < 3; i++) const ActivityRowSkeleton(),
      ],
    ),
  );
}
