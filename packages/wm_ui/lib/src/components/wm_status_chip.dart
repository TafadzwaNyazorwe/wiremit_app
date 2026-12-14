import 'package:flutter/widgets.dart';

import '../tokens/wm_colors.dart';
import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';
import 'wm_icon.dart';

enum WmTone {
  success,
  warning,
  error,
  neutral,
  accent;

  Color ink(WmColors colors) => switch (this) {
    success => colors.success,
    warning => colors.warning,
    error => colors.error,
    neutral => colors.textSecondary,
    accent => colors.background,
  };

  Color fill(WmColors colors) => switch (this) {
    success => colors.successSoft,
    warning => colors.warningSoft,
    error => colors.errorSoft,
    neutral => colors.surfaceMuted,
    accent => colors.textPrimary,
  };
}

class WmStatusChip extends StatelessWidget {
  const WmStatusChip({
    super.key,
    required this.label,
    required this.tone,
    this.icon,
    this.semanticLabel,
  });

  final String label;
  final WmTone tone;
  final WmIcons? icon;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.wm.colors;
    final ink = tone.ink(colors);
    return Semantics(
      label: semanticLabel ?? label,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: WmMotion.of(context),
        curve: WmMotion.curve,
        padding: const EdgeInsets.symmetric(
          horizontal: WmSpace.md,
          vertical: WmSpace.xs,
        ),
        decoration: BoxDecoration(
          color: tone.fill(colors),
          borderRadius: WmRadius.pill,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              WmIcon(icon!, color: ink, size: WmSize.iconSmall),
              const SizedBox(width: WmSpace.xs),
            ],
            Flexible(
              child: Text(
                label,
                style: context.wm.text.caption.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
