import 'package:flutter/widgets.dart';

import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';
import 'wm_pressable.dart';

class WmShutterButton extends StatelessWidget {
  const WmShutterButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.wm.colors;
    final enabled = onPressed != null;
    return WmPressable(
      semanticLabel: label,
      onPressed: onPressed,
      builder: (context, pressed) => Container(
        width: 72,
        height: 72,
        padding: const EdgeInsets.all(WmSpace.xs),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            width: 3,
            color: enabled ? colors.textPrimary : colors.border,
          ),
        ),
        child: AnimatedContainer(
          duration: WmMotion.of(context),
          curve: WmMotion.curve,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: !enabled
                ? colors.surfaceMuted
                : pressed
                ? colors.primaryPressed
                : colors.primary,
          ),
        ),
      ),
    );
  }
}
