import 'package:flutter/widgets.dart';

import '../tokens/wm_colors.dart';
import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';
import 'wm_icon.dart';
import 'wm_pressable.dart';

class WmListRow extends StatelessWidget {
  const WmListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.showChevron = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    if (onTap == null) return MergeSemantics(child: _content(context, false));
    return MergeSemantics(
      child: WmPressable(
        onPressed: onTap,
        borderRadius: WmRadius.card,
        builder: _content,
      ),
    );
  }

  Widget _content(BuildContext context, bool pressed) {
    final type = context.wm.text;
    final colors = context.wm.colors;
    final large = WmScale.isLarge(context);
    return Container(
      constraints: const BoxConstraints(minHeight: WmSize.touch),
      padding: const EdgeInsets.symmetric(vertical: WmSpace.sm),
      decoration: BoxDecoration(
        color: pressed ? colors.primarySoft : WmColors.transparent,
        borderRadius: WmRadius.input,
      ),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: WmSpace.md)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: type.body),
                if (subtitle != null) Text(subtitle!, style: type.caption),
                if (large && trailing != null) ...[
                  const SizedBox(height: WmSpace.xs),
                  trailing!,
                ],
              ],
            ),
          ),
          if (!large && trailing != null) ...[
            const SizedBox(width: WmSpace.md),
            trailing!,
          ],
          if (showChevron) ...[
            const SizedBox(width: WmSpace.sm),
            WmIcon(WmIcons.chevronRight, color: colors.textSecondary),
          ],
        ],
      ),
    );
  }
}
