import 'package:flutter/widgets.dart';

import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';

class WmStepIndicator extends StatelessWidget {
  const WmStepIndicator({
    super.key,
    required this.step,
    required this.total,
    required this.label,
  });

  final int step;
  final int total;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.wm.colors;
    final text = 'Step $step of $total: $label';
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 1; i <= total; i++) ...[
                if (i > 1) const SizedBox(width: WmSpace.xs),
                Expanded(
                  child: AnimatedContainer(
                    duration: WmMotion.of(context),
                    curve: WmMotion.curve,
                    height: 4,
                    decoration: BoxDecoration(
                      color: i <= step ? colors.primaryInk : colors.border,
                      borderRadius: WmRadius.pill,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: WmSpace.sm),
          Text(text, style: context.wm.text.caption),
        ],
      ),
    );
  }
}
