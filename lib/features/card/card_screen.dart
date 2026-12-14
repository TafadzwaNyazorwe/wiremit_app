import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/navigation.dart';
import '../../app/preferences.dart';
import '../../app/providers.dart';
import '../../core/formatters.dart';
import '../../domain/models.dart';
import '../../widgets/protected_screen.dart';
import '../dashboard/dashboard_controller.dart';
import '../wallet/wallet_flow_screen.dart';
import 'card_controller.dart';

class CardScreen extends ConsumerWidget {
  const CardScreen({super.key, this.pushed = false});

  final bool pushed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardProvider);
    final data = state.data;
    final content = Column(
      children: [
        WmAppBar(
          title: 'Your card',
          onBack: pushed ? () => Navigator.of(context).pop() : null,
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              WmSpace.screen,
              WmSpace.sm,
              WmSpace.screen,
              WmSpace.xl,
            ),
            child: data != null
                ? _CardContent(customer: data.customer, card: data.card)
                : state.failed
                ? Padding(
                    padding: const EdgeInsets.only(top: WmSpace.xxl * 2),
                    child: WmMessage(
                      icon: WmIcons.alert,
                      tone: WmTone.error,
                      title: 'We could not load your card',
                      body: 'Your card still works. Check your connection.',
                      actions: [
                        WmButton.primary(
                          label: 'Try again',
                          onPressed: ref
                              .read(dashboardProvider.notifier)
                              .refresh,
                        ),
                      ],
                    ),
                  )
                : const _CardSkeleton(),
          ),
        ),
      ],
    );
    return ProtectedScreen(
      child: pushed ? Scaffold(body: SafeArea(child: content)) : content,
    );
  }
}

class _CardContent extends ConsumerStatefulWidget {
  const _CardContent({required this.customer, required this.card});

  final Customer customer;
  final PaymentCard card;

  @override
  ConsumerState<_CardContent> createState() => _CardContentState();
}

class _CardContentState extends ConsumerState<_CardContent> {
  late final AppLifecycleListener _lifecycle;

  static const _background = {
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  };

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        if (_background.contains(state)) {
          ref.read(cardRevealProvider.notifier).hide();
        }
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _toggleDetails(bool revealed) {
    final controller = ref.read(cardRevealProvider.notifier);
    if (revealed) {
      controller.hide();
    } else {
      controller.reveal(widget.card.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(cardRevealProvider.select((s) => s.revealed), (_, revealed) {
      final state = WidgetsBinding.instance.lifecycleState;
      if (revealed &&
          (state == AppLifecycleState.paused ||
              state == AppLifecycleState.hidden)) {
        ref.read(cardRevealProvider.notifier).hide();
      }
    });
    final colors = context.wm.colors;
    final text = context.wm.text;
    final card = widget.card;
    final reveal = ref.watch(cardRevealProvider);
    final controls = ref.watch(cardControlsProvider);
    final notifier = ref.read(cardControlsProvider.notifier);
    final secrets = reveal.secrets;
    final expiry = Formatters.expiry(card.expiryMonth, card.expiryYear);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WmPaymentCard(
          holder: widget.customer.fullName,
          number: secrets?.number ?? Formatters.maskedNumber(card.last4),
          securityCode: secrets?.securityCode,
          expiry: expiry,
          semanticLabel: secrets == null
              ? '${card.product} ending ${Formatters.spokenDigits(card.last4)}, '
                    'expires $expiry'
              : 'Card number ${Formatters.spokenDigits(secrets.number)}, '
                    'security code '
                    '${Formatters.spokenDigits(secrets.securityCode)}, '
                    'expires $expiry',
        ),
        if (reveal.revealed)
          Padding(
            padding: const EdgeInsets.only(top: WmSpace.sm),
            child: Text(
              'Details hide in ${Formatters.countdown(reveal.secondsLeft)}',
              textAlign: TextAlign.center,
              style: text.caption,
            ),
          ),
        const SizedBox(height: WmSpace.lg),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _CardAction(
                icon: WmIcons.snowflake,
                label: controls.frozen ? 'Unfreeze' : 'Freeze',
                active: controls.frozen,
                onPressed: () => notifier.setFrozen(!controls.frozen),
              ),
            ),
            Expanded(
              child: _CardAction(
                icon: reveal.revealed ? WmIcons.eyeOff : WmIcons.eye,
                label: reveal.revealed ? 'Hide details' : 'Show details',
                active: reveal.revealed,
                onPressed: reveal.busy
                    ? null
                    : () => _toggleDetails(reveal.revealed),
              ),
            ),
            Expanded(
              child: _CardAction(
                icon: WmIcons.limits,
                label: 'Limits',
                onPressed: () => _showLimits(context),
              ),
            ),
          ],
        ),
        if (reveal.message != null) ...[
          const SizedBox(height: WmSpace.md),
          Semantics(
            liveRegion: true,
            child: WmBanner(
              icon: WmIcons.lock,
              tone: WmTone.warning,
              message: reveal.message!,
            ),
          ),
        ],
        const SizedBox(height: WmSpace.lg),
        _WalletSection(
          customer: widget.customer,
          card: card,
          frozen: controls.frozen,
        ),
        const SizedBox(height: WmSpace.lg),
        const WmSectionHeader(title: 'Card settings'),
        WmListRow(
          title: 'Status',
          trailing: controls.frozen
              ? const WmStatusChip(
                  label: 'Frozen',
                  tone: WmTone.neutral,
                  icon: WmIcons.snowflake,
                )
              : const WmStatusChip(label: 'Active', tone: WmTone.success),
        ),
        Divider(height: 1, color: colors.border),
        WmSwitchRow(
          label: 'Contactless payments',
          value: controls.contactless,
          onChanged: controls.frozen ? null : notifier.setContactless,
        ),
        Divider(height: 1, color: colors.border),
        WmSwitchRow(
          label: 'Online payments',
          value: controls.online,
          onChanged: controls.frozen ? null : notifier.setOnline,
        ),
      ],
    );
  }

  void _showLimits(BuildContext context) {
    final verified =
        ref.read(preferencesProvider).identity == IdentityStatus.verified;
    showWmSheet<void>(
      context,
      title: 'Card limits',
      children: (context) => [
        WmListRow(
          title: 'Card payments',
          subtitle: 'Per day',
          trailing: WmAmount(
            verified ? 'USD 5,000.00' : 'USD 1,000.00',
            style: context.wm.text.body,
          ),
        ),
        WmListRow(
          title: 'Cash withdrawals',
          subtitle: 'Per day',
          trailing: WmAmount(
            verified ? 'USD 1,000.00' : 'USD 200.00',
            style: context.wm.text.body,
          ),
        ),
        if (!verified) ...[
          const SizedBox(height: WmSpace.sm),
          const WmBanner(
            icon: WmIcons.shield,
            tone: WmTone.neutral,
            message: 'Limits go up once your identity is verified.',
          ),
        ],
        const SizedBox(height: WmSpace.lg),
        WmButton.secondary(
          label: 'Close',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class _WalletSection extends ConsumerWidget {
  const _WalletSection({
    required this.customer,
    required this.card,
    required this.frozen,
  });

  final Customer customer;
  final PaymentCard card;
  final bool frozen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final platform = ref.watch(walletPlatformProvider);
    final added =
        ref.watch(preferencesProvider.select((p) => p.wallet)) ==
        WalletStatus.added;
    if (added) {
      return WmSurface(
        child: Row(
          children: [
            const WmWalletGlyph(),
            const SizedBox(width: WmSpace.md),
            Expanded(
              child: Text(
                'In ${platform.name}',
                style: context.wm.text.body.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            WmIcon(WmIcons.check, color: context.wm.colors.success),
          ],
        ),
      );
    }
    return Column(
      children: [
        WmWalletButton(
          brand: platform.brand,
          onPressed: frozen
              ? null
              : () => pushPage<void>(
                  context,
                  WalletFlowScreen(customer: customer, card: card),
                ),
        ),
        if (frozen) ...[
          const SizedBox(height: WmSpace.sm),
          Text(
            'Unfreeze your card to add it to ${platform.name}',
            textAlign: TextAlign.center,
            style: context.wm.text.caption,
          ),
        ],
      ],
    );
  }
}

class _CardAction extends StatelessWidget {
  const _CardAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.active = false,
  });

  final WmIcons icon;
  final String label;
  final VoidCallback? onPressed;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = context.wm.colors;
    return WmPressable(
      semanticLabel: label,
      borderRadius: WmRadius.card,
      onPressed: onPressed,
      builder: (context, pressed) => Column(
        children: [
          AnimatedContainer(
            duration: WmMotion.of(context),
            curve: WmMotion.curve,
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active
                  ? colors.primary
                  : pressed
                  ? colors.border
                  : colors.primarySoft,
            ),
            child: WmIcon(
              icon,
              color: active ? colors.onPrimary : colors.primaryInk,
            ),
          ),
          const SizedBox(height: WmSpace.sm),
          Text(
            label,
            textAlign: TextAlign.center,
            style: context.wm.text.caption.copyWith(color: colors.textPrimary),
          ),
        ],
      ),
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) => const WmSkeletonGroup(
    label: 'Loading your card',
    child: Column(
      children: [
        WmSkeleton(height: 190, radius: WmRadius.card),
        SizedBox(height: WmSpace.xl),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            WmSkeleton.circle(size: 56),
            WmSkeleton.circle(size: 56),
            WmSkeleton.circle(size: 56),
          ],
        ),
        SizedBox(height: WmSpace.xl),
        WmSkeleton(height: 52, radius: WmRadius.pill),
        SizedBox(height: WmSpace.xl),
        WmSkeleton(height: 48),
      ],
    ),
  );
}
