import 'package:flutter/widgets.dart';

import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';

class WmSurface extends StatelessWidget {
  const WmSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(WmSpace.lg),
    this.color,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.wm.colors;
    return Semantics(
      container: true,
      child: Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: color ?? colors.surface,
          borderRadius: WmRadius.card,
          border: Border.all(color: colors.border),
        ),
        child: child,
      ),
    );
  }
}

class WmSectionHeader extends StatelessWidget {
  const WmSectionHeader({super.key, required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: WmSize.touch),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: context.wm.text.heading),
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}
