import 'package:flutter/widgets.dart';

import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';
import 'wm_icon.dart';

class WmSwitchRow extends StatelessWidget {
  const WmSwitchRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.wm.colors;
    final type = context.wm.text;
    final enabled = onChanged != null;
    final on = enabled && value;
    return MergeSemantics(
      child: Semantics(
        toggled: value,
        enabled: enabled,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? () => onChanged!(!value) : null,
          child: Container(
            constraints: const BoxConstraints(minHeight: WmSize.touch),
            padding: const EdgeInsets.symmetric(vertical: WmSpace.sm),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: type.body.copyWith(
                          color: enabled
                              ? colors.textPrimary
                              : colors.textSecondary,
                        ),
                      ),
                      if (subtitle != null)
                        Text(subtitle!, style: type.caption),
                    ],
                  ),
                ),
                const SizedBox(width: WmSpace.md),
                AnimatedContainer(
                  duration: WmMotion.of(context),
                  curve: WmMotion.curve,
                  width: 48,
                  height: 28,
                  padding: const EdgeInsets.all(3),
                  alignment: value
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  decoration: BoxDecoration(
                    color: on ? colors.primary : colors.surfaceMuted,
                    borderRadius: WmRadius.pill,
                    border: Border.all(
                      color: on ? colors.primaryInk : colors.borderStrong,
                    ),
                  ),
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: on ? colors.onPrimary : colors.borderStrong,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class WmCheckboxRow extends StatelessWidget {
  const WmCheckboxRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.wm.colors;
    final enabled = onChanged != null;
    return MergeSemantics(
      child: Semantics(
        checked: value,
        enabled: enabled,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? () => onChanged!(!value) : null,
          child: Container(
            constraints: const BoxConstraints(minHeight: WmSize.touch),
            padding: const EdgeInsets.symmetric(vertical: WmSpace.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: WmMotion.of(context),
                  curve: WmMotion.curve,
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: value ? colors.primary : colors.surface,
                    borderRadius: WmRadius.input,
                    border: Border.all(
                      color: value ? colors.primaryInk : colors.borderStrong,
                      width: 1.5,
                    ),
                  ),
                  child: value
                      ? WmIcon(
                          WmIcons.check,
                          color: colors.onPrimary,
                          size: WmSize.iconSmall,
                        )
                      : null,
                ),
                const SizedBox(width: WmSpace.md),
                Expanded(child: Text(label, style: context.wm.text.body)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
