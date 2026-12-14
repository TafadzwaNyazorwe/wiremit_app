import 'package:flutter/widgets.dart';
import 'package:wm_ui/wm_ui.dart';

import '../domain/models.dart';

class ActivityStatusChip extends StatelessWidget {
  const ActivityStatusChip(this.status, {super.key});

  final ActivityStatus status;

  @override
  Widget build(BuildContext context) => switch (status) {
    ActivityStatus.pending => const WmStatusChip(
      label: 'Pending',
      tone: WmTone.warning,
    ),
    ActivityStatus.paid => const WmStatusChip(
      label: 'Paid',
      tone: WmTone.success,
    ),
    ActivityStatus.failed => const WmStatusChip(
      label: 'Failed',
      tone: WmTone.error,
    ),
    ActivityStatus.cancelled => const WmStatusChip(
      label: 'Cancelled',
      tone: WmTone.neutral,
    ),
  };
}

class WalletStatusChip extends StatelessWidget {
  const WalletStatusChip({
    super.key,
    required this.status,
    required this.walletName,
  });

  final WalletStatus status;
  final String walletName;

  @override
  Widget build(BuildContext context) => status == WalletStatus.added
      ? WmStatusChip(
          label: 'In $walletName',
          tone: WmTone.success,
          icon: WmIcons.check,
        )
      : const WmStatusChip(label: 'Not in wallet', tone: WmTone.neutral);
}

class IdentityStatusChip extends StatelessWidget {
  const IdentityStatusChip(this.status, {super.key});

  final IdentityStatus status;

  @override
  Widget build(BuildContext context) => switch (status) {
    IdentityStatus.notStarted => const WmStatusChip(
      label: 'Not started',
      tone: WmTone.neutral,
    ),
    IdentityStatus.inReview => const WmStatusChip(
      label: 'In review',
      tone: WmTone.warning,
    ),
    IdentityStatus.verified => const WmStatusChip(
      label: 'Verified',
      tone: WmTone.success,
      icon: WmIcons.check,
    ),
  };
}
