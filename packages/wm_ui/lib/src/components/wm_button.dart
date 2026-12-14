import 'package:flutter/material.dart';

import '../tokens/wm_colors.dart';
import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';
import 'wm_icon.dart';
import 'wm_pressable.dart';

enum WmButtonKind { primary, secondary, text }

class WmButton extends StatelessWidget {
  const WmButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = true,
    this.semanticLabel,
  }) : kind = WmButtonKind.primary;

  const WmButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = true,
    this.semanticLabel,
  }) : kind = WmButtonKind.secondary;

  const WmButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.semanticLabel,
  }) : kind = WmButtonKind.text;

  final WmButtonKind kind;
  final String label;
  final VoidCallback? onPressed;
  final WmIcons? icon;
  final bool loading;
  final bool expand;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.wm.colors;
    final enabled = onPressed != null && !loading;
    final isText = kind == WmButtonKind.text;
    return WmPressable(
      onPressed: enabled ? onPressed : null,
      semanticLabel: loading ? '$label, in progress' : semanticLabel ?? label,
      builder: (context, pressed) {
        final active = enabled || loading;
        final filled = pressed ? colors.primaryPressed : colors.primary;
        final clear = pressed ? colors.primarySoft : WmColors.transparent;
        final ink = active ? colors.primaryInk : colors.textSecondary;
        final (fill, text, line) = switch (kind) {
          WmButtonKind.primary =>
            active
                ? (filled, colors.onPrimary, filled)
                : (
                    colors.surfaceMuted,
                    colors.textSecondary,
                    colors.surfaceMuted,
                  ),
          WmButtonKind.secondary => (
            clear,
            ink,
            active ? colors.primaryInk : colors.border,
          ),
          WmButtonKind.text => (clear, ink, WmColors.transparent),
        };
        return AnimatedContainer(
          duration: WmMotion.of(context),
          curve: WmMotion.curve,
          width: expand ? double.infinity : null,
          constraints: BoxConstraints(
            minHeight: isText ? WmSize.touch : WmSize.button,
            minWidth: WmSize.touch,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: isText ? WmSpace.sm : WmSpace.xl,
            vertical: WmSpace.md,
          ),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: WmRadius.pill,
            border: Border.all(color: line, width: 1.5),
          ),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (loading) ...[
                _Progress(color: text),
                const SizedBox(width: WmSpace.md),
              ] else if (icon != null) ...[
                WmIcon(icon!, color: text),
                const SizedBox(width: WmSpace.sm),
              ],
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: context.wm.text.button.copyWith(color: text),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    if (WmMotion.reduced(context)) return WmIcon(WmIcons.clock, color: color);
    return SizedBox.square(
      dimension: 20,
      child: CircularProgressIndicator(strokeWidth: 2, color: color),
    );
  }
}
