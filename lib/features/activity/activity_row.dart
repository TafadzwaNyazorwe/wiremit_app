import 'package:flutter/widgets.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../widgets/status_labels.dart';
import 'activity_controller.dart';

class ActivityRow extends StatelessWidget {
  const ActivityRow(this.data, {super.key});

  final ActivityRowData data;

  @override
  Widget build(BuildContext context) {
    final large = WmScale.isLarge(context);
    return WmListRow(
      title: data.name,
      subtitle: data.when,
      leading: WmAvatar(initials: data.initials),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: large
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.end,
        children: [
          WmAmount(
            data.amount,
            style: context.wm.text.body,
            alignment: large ? Alignment.centerLeft : Alignment.centerRight,
          ),
          const SizedBox(height: WmSpace.xs),
          ActivityStatusChip(data.status),
        ],
      ),
    );
  }
}

class ActivityRowSkeleton extends StatelessWidget {
  const ActivityRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: WmSpace.md),
    child: Row(
      children: [
        WmSkeleton.circle(),
        SizedBox(width: WmSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WmSkeleton(width: 120, height: 14),
              SizedBox(height: WmSpace.sm),
              WmSkeleton(width: 80, height: 12),
            ],
          ),
        ),
        WmSkeleton(width: 72, height: 14),
      ],
    ),
  );
}
