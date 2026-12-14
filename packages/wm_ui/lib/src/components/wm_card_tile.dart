import 'package:flutter/widgets.dart';

import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';
import 'wm_payment_card.dart';
import 'wm_pressable.dart';
import 'wm_surface.dart';

class WmCardTile extends StatelessWidget {
  const WmCardTile({
    super.key,
    required this.title,
    required this.subtitle,
    this.status,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final Widget? status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return WmSurface(
      padding: const EdgeInsets.symmetric(
        horizontal: WmSpace.lg,
        vertical: WmSpace.sm,
      ),
      child: onTap == null
          ? MergeSemantics(child: _content(context, false))
          : MergeSemantics(
              child: WmPressable(
                onPressed: onTap,
                borderRadius: WmRadius.card,
                builder: _content,
              ),
            ),
    );
  }

  Widget _content(BuildContext context, bool pressed) {
    final text = context.wm.text;
    return AnimatedOpacity(
      duration: WmMotion.of(context),
      opacity: pressed ? 0.6 : 1,
      child: Container(
        constraints: const BoxConstraints(minHeight: WmSize.touch),
        padding: const EdgeInsets.symmetric(vertical: WmSpace.sm),
        child: Row(
          children: [
            const WmCardThumb(),
            const SizedBox(width: WmSpace.md),
            Expanded(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: WmSpace.sm,
                runSpacing: WmSpace.xs,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: text.body),
                      Text(subtitle, style: text.caption),
                    ],
                  ),
                  ?status,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WmCardThumb extends StatelessWidget {
  const WmCardThumb({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.wm.colors;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: WmRadius.input,
        child: Container(
          width: 56,
          height: 36,
          color: colors.cardFace,
          child: CustomPaint(painter: WmCardArt(colors.cardFaceAccent)),
        ),
      ),
    );
  }
}
