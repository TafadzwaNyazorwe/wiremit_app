import 'package:flutter/material.dart';

import '../tokens/wm_colors.dart';
import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';
import 'wm_icon.dart';

class WmPressable extends StatefulWidget {
  const WmPressable({
    super.key,
    required this.onPressed,
    required this.builder,
    this.semanticLabel,
    this.borderRadius = WmRadius.pill,
  });

  final VoidCallback? onPressed;
  final Widget Function(BuildContext context, bool pressed) builder;
  final String? semanticLabel;
  final BorderRadius borderRadius;

  @override
  State<WmPressable> createState() => _WmPressableState();
}

class _WmPressableState extends State<WmPressable> {
  bool _pressed = false;
  bool _focused = false;

  void _setPressed(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      onTap: widget.semanticLabel != null ? widget.onPressed : null,
      child: FocusableActionDetector(
        enabled: enabled,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => _setPressed(true) : null,
          onTapUp: enabled ? (_) => _setPressed(false) : null,
          onTapCancel: enabled ? () => _setPressed(false) : null,
          onTap: widget.onPressed,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: widget.borderRadius,
              border: _focused
                  ? Border.all(color: context.wm.colors.textPrimary, width: 2)
                  : null,
            ),
            child: widget.builder(context, _pressed && enabled),
          ),
        ),
      ),
    );
  }
}

class WmIconButton extends StatelessWidget {
  const WmIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
  });

  final WmIcons icon;
  final String label;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return WmPressable(
      onPressed: onPressed,
      semanticLabel: label,
      builder: (context, pressed) => AnimatedContainer(
        duration: WmMotion.of(context),
        curve: WmMotion.curve,
        width: WmSize.touch,
        height: WmSize.touch,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: pressed ? context.wm.colors.primarySoft : WmColors.transparent,
        ),
        child: WmIcon(icon, color: color),
      ),
    );
  }
}
