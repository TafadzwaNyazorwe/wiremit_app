import 'package:flutter/widgets.dart';

import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';
import 'wm_amount.dart';

class WmPaymentCard extends StatelessWidget {
  const WmPaymentCard({
    super.key,
    required this.holder,
    required this.number,
    required this.expiry,
    required this.semanticLabel,
    this.securityCode,
  });

  final String holder;
  final String number;
  final String expiry;
  final String semanticLabel;
  final String? securityCode;

  @override
  Widget build(BuildContext context) {
    final colors = context.wm.colors;
    final type = context.wm.text;
    final brand = type.button.copyWith(color: colors.onCardFace);
    final muted = type.caption.copyWith(color: colors.onCardFaceMuted);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: WmRadius.card,
        child: ColoredBox(
          color: colors.cardFace,
          child: CustomPaint(
            painter: WmCardArt(colors.cardFaceAccent),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(WmSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text('wiremit', style: brand)),
                      Text('VISA', style: brand),
                    ],
                  ),
                  const SizedBox(height: WmSpace.xxl + WmSpace.md),
                  WmAmount(
                    number,
                    style: type.title.copyWith(
                      color: colors.onCardFace,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: WmSpace.xxl + WmSpace.md),
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      spacing: WmSpace.lg,
                      runSpacing: WmSpace.xs,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        Text(holder.toUpperCase(), style: muted),
                        if (securityCode != null)
                          Text('CVV $securityCode', style: muted),
                        Text(expiry, style: muted),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class WmCardArt extends CustomPainter {
  const WmCardArt(this.accent);

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = accent.withValues(alpha: 0.45);
    canvas.drawCircle(
      Offset(size.width * 0.94, size.height * 0.98),
      size.height * 0.62,
      paint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.72, size.height * 1.18),
      size.height * 0.52,
      paint,
    );
  }

  @override
  bool shouldRepaint(WmCardArt old) => old.accent != accent;
}
