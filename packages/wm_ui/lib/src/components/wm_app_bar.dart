import 'package:flutter/widgets.dart';

import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';
import 'wm_icon.dart';
import 'wm_pressable.dart';

class WmAppBar extends StatelessWidget {
  const WmAppBar({super.key, required this.title, this.onBack, this.onClose});

  final String title;
  final VoidCallback? onBack;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: EdgeInsets.only(
        left: onBack == null ? WmSpace.screen : WmSpace.sm,
        right: onClose == null ? WmSpace.screen : WmSpace.sm,
      ),
      child: Row(
        children: [
          if (onBack != null) ...[
            WmIconButton(icon: WmIcons.back, label: 'Back', onPressed: onBack),
            const SizedBox(width: WmSpace.xs),
          ],
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: context.wm.text.heading),
            ),
          ),
          if (onClose != null)
            WmIconButton(
              icon: WmIcons.close,
              label: 'Close',
              onPressed: onClose,
            ),
        ],
      ),
    );
  }
}
