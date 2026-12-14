import 'package:flutter/widgets.dart';

import '../tokens/wm_colors.dart';
import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';

class WmSegmentedControl<T> extends StatelessWidget {
  const WmSegmentedControl({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    required this.semanticLabel,
  });

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T>? onChanged;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.wm.colors;
    final stacked = WmScale.of(context) > 1.5;
    final segments = [
      for (final option in options.entries)
        _Segment(
          label: option.value,
          selected: option.key == selected,
          onTap: onChanged == null ? null : () => onChanged!(option.key),
        ),
    ];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: Container(
        padding: const EdgeInsets.all(WmSpace.xs),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: stacked
              ? const BorderRadius.all(Radius.circular(WmSpace.xxl))
              : WmRadius.pill,
          border: Border.all(color: colors.borderStrong),
        ),
        child: stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: segments,
              )
            : Row(
                children: [
                  for (final segment in segments) Expanded(child: segment),
                ],
              ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.wm.colors;
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      enabled: onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: WmMotion.of(context),
          curve: WmMotion.curve,
          constraints: const BoxConstraints(minHeight: WmSize.touch),
          padding: const EdgeInsets.symmetric(
            horizontal: WmSpace.sm,
            vertical: WmSpace.xs,
          ),
          decoration: BoxDecoration(
            color: selected ? colors.primary : WmColors.transparent,
            borderRadius: WmRadius.pill,
          ),
          child: Center(
            heightFactor: 1,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: context.wm.text.caption.copyWith(
                color: selected ? colors.onPrimary : colors.textPrimary,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
