import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/providers.dart';
import '../../app/shell.dart';
import '../../core/formatters.dart';
import '../../domain/models.dart';
import '../../widgets/app_page.dart';
import '../../widgets/protected_screen.dart';
import 'wallet_controller.dart';

class WalletFlowScreen extends ConsumerWidget {
  const WalletFlowScreen({
    super.key,
    required this.customer,
    required this.card,
  });

  final Customer customer;
  final PaymentCard card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(walletControllerProvider.select((s) => s.step), (_, step) {
      if (step == WalletStep.added) HapticFeedback.mediumImpact();
      if (step == WalletStep.failed) HapticFeedback.heavyImpact();
    });
    final state = ref.watch(walletControllerProvider);
    final walletName = ref.watch(walletPlatformProvider).name;
    return ProtectedScreen(
      child: PopScope(
        canPop: state.step != WalletStep.adding && !state.verifying,
        child: ColoredBox(
          color: context.wm.colors.background,
          child: AnimatedSwitcher(
            duration: WmMotion.of(context),
            switchInCurve: WmMotion.curve,
            child: switch (state.step) {
              WalletStep.confirm => _ConfirmStep(
                customer: customer,
                card: card,
                walletName: walletName,
              ),
              WalletStep.adding => _AddingStep(walletName: walletName),
              WalletStep.added => _AddedStep(
                card: card,
                walletName: walletName,
              ),
              WalletStep.failed => _FailedStep(
                failure: state.failure!,
                walletName: walletName,
              ),
            },
          ),
        ),
      ),
    );
  }
}

class _ConfirmStep extends ConsumerWidget {
  const _ConfirmStep({
    required this.customer,
    required this.card,
    required this.walletName,
  });

  final Customer customer;
  final PaymentCard card;
  final String walletName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(walletControllerProvider);
    final controller = ref.read(walletControllerProvider.notifier);
    final text = context.wm.text;
    void leave() => Navigator.of(context).pop();
    return AppPage(
      title: 'Add to $walletName',
      onBack: state.verifying ? null : leave,
      bottom: [
        WmButton.primary(
          label: 'Verify and add card',
          loading: state.verifying,
          onPressed: state.canSubmit
              ? () {
                  FocusScope.of(context).unfocus();
                  controller.submit(card.id);
                }
              : null,
        ),
        WmButton.text(
          label: 'Cancel',
          onPressed: state.verifying ? null : leave,
        ),
      ],
      children: [
        WmCardTile(
          title: '${card.product} ${Formatters.shortMasked(card.last4)}',
          subtitle:
              '${customer.fullName} · Expires '
              '${Formatters.expiry(card.expiryMonth, card.expiryYear)}',
        ),
        const SizedBox(height: WmSpace.xl),
        Semantics(
          header: true,
          child: Text("Confirm it's you", style: text.title),
        ),
        const SizedBox(height: WmSpace.xs),
        Text(
          'We sent a 6-digit code to ${customer.maskedPhone}.',
          style: text.caption,
        ),
        const SizedBox(height: WmSpace.lg),
        WmCodeInput(
          label: '6-digit code',
          value: state.code,
          error: state.error,
          enabled: !state.verifying,
          onChanged: controller.setCode,
        ),
        const SizedBox(height: WmSpace.xs),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: WmSize.touch),
            child: Center(
              heightFactor: 1,
              child: state.resendSeconds > 0
                  ? Text(
                      'Resend code in '
                      '${Formatters.countdown(state.resendSeconds)}',
                      style: text.caption,
                    )
                  : WmButton.text(
                      label: 'Resend code',
                      onPressed: controller.resend,
                    ),
            ),
          ),
        ),
        WmCheckboxRow(
          label: 'I agree to the card terms for digital wallets',
          value: state.termsAccepted,
          onChanged: state.verifying ? null : controller.setTerms,
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: WmButton.text(
            label: 'Read the card terms',
            onPressed: () => _showTerms(context),
          ),
        ),
      ],
    );
  }

  void _showTerms(BuildContext context) {
    final body = context.wm.text.body;
    showWmSheet<void>(
      context,
      title: 'Card terms for digital wallets',
      children: (context) => [
        for (final term in [
          'Payments you make with $walletName use the same card, balance and '
              'limits as your Wiremit Visa.',
          'Keep your phone locked. Anyone who can unlock it may be able to pay '
              'with your card.',
          'If you lose your phone, freeze your card in this app straight away.',
          '$walletName gets a substitute card number, not your real one.',
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: WmSpace.md),
            child: Text(term, style: body),
          ),
        const SizedBox(height: WmSpace.sm),
        WmButton.primary(
          label: 'Done',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class _AddingStep extends StatelessWidget {
  const _AddingStep({required this.walletName});

  final String walletName;

  @override
  Widget build(BuildContext context) {
    final colors = context.wm.colors;
    return AppPage(
      title: 'Add to $walletName',
      centered: true,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            'Adding your card',
            textAlign: TextAlign.center,
            style: context.wm.text.title,
          ),
        ),
        const SizedBox(height: WmSpace.xl),
        if (!WmMotion.reduced(context)) ...[
          ClipRRect(
            borderRadius: WmRadius.pill,
            child: LinearProgressIndicator(
              minHeight: 4,
              color: colors.primaryInk,
              backgroundColor: colors.border,
            ),
          ),
          const SizedBox(height: WmSpace.lg),
        ],
        WmSurface(
          child: Column(
            children: [
              WmListRow(
                title: 'Code confirmed',
                leading: WmIcon(WmIcons.check, color: colors.success),
              ),
              WmListRow(
                title: 'Setting up in $walletName',
                subtitle: 'Keep the app open',
                leading: WmIcon(WmIcons.clock, color: colors.primaryInk),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AddedStep extends ConsumerWidget {
  const _AddedStep({required this.card, required this.walletName});

  final PaymentCard card;
  final String walletName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void finish() {
      ref.read(shellTabProvider.notifier).state = ShellTab.home;
      Navigator.of(context).popUntil((route) => route.isFirst);
    }

    return AppPage(
      title: 'Add to $walletName',
      centered: true,
      bottom: [
        WmButton.primary(label: 'Done', onPressed: finish),
        WmButton.text(
          label: 'View card',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      children: [
        Semantics(
          liveRegion: true,
          child: WmMessage(
            icon: WmIcons.check,
            tone: WmTone.success,
            title: 'Card added',
            body:
                '${card.product} ${Formatters.shortMasked(card.last4)} is ready '
                'to use in $walletName.',
          ),
        ),
        const SizedBox(height: WmSpace.xl),
        const WmSurface(
          child: Column(
            children: [
              WmListRow(
                title: 'Pay in shops',
                subtitle: 'Unlock your phone and hold it near the reader',
                leading: WmIcon(WmIcons.wallet),
              ),
              WmListRow(
                title: 'Lost your phone?',
                subtitle: 'Freeze your card here at any time',
                leading: WmIcon(WmIcons.snowflake),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FailedStep extends ConsumerWidget {
  const _FailedStep({required this.failure, required this.walletName});

  final WalletFailure failure;
  final String walletName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (title, body, retry) = switch (failure) {
      WalletFailure.tooManyCodes => (
        'Too many wrong codes',
        'Your card was not added and nothing has changed. '
            'Ask for a new code to try again.',
        'Send a new code',
      ),
      WalletFailure.notEligible => (
        'This card cannot be added',
        '$walletName does not support this card yet. '
            'It still works as normal in shops and online.',
        null,
      ),
      WalletFailure.connection => (
        'We could not add your card',
        'Your card was not added. Check your connection and try again.',
        'Try again',
      ),
    };
    void leave() => Navigator.of(context).pop();
    return AppPage(
      title: 'Add to $walletName',
      onBack: leave,
      centered: true,
      bottom: [
        if (retry != null)
          WmButton.primary(
            label: retry,
            onPressed: ref.read(walletControllerProvider.notifier).restart,
          ),
        if (retry == null)
          WmButton.primary(label: 'Back to card', onPressed: leave)
        else
          WmButton.text(label: 'Back to card', onPressed: leave),
      ],
      children: [
        Semantics(
          liveRegion: true,
          child: WmMessage(
            icon: WmIcons.alert,
            tone: WmTone.error,
            title: title,
            body: body,
          ),
        ),
      ],
    );
  }
}
