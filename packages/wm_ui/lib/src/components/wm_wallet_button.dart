import 'package:flutter/widgets.dart';

import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';
import 'wm_pressable.dart';

enum WmWalletBrand {
  google('Add to Google Wallet'),
  apple('Add to Apple Wallet');

  const WmWalletBrand(this.label);

  final String label;
}

class WmWalletButton extends StatelessWidget {
  const WmWalletButton({
    super.key,
    required this.brand,
    required this.onPressed,
  });

  final WmWalletBrand brand;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.wm.colors;
    final enabled = onPressed != null;
    return WmPressable(
      onPressed: onPressed,
      semanticLabel: brand.label,
      builder: (context, pressed) => Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: WmSize.button),
        padding: const EdgeInsets.symmetric(
          horizontal: WmSpace.xl,
          vertical: WmSpace.md,
        ),
        decoration: BoxDecoration(
          color: !enabled
              ? colors.surfaceMuted
              : pressed
              ? colors.walletButtonPressed
              : colors.walletButton,
          borderRadius: WmRadius.pill,
          border: Border.all(
            color: enabled ? colors.walletButtonBorder : colors.border,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            WmWalletGlyph(muted: !enabled),
            const SizedBox(width: WmSpace.md),
            Flexible(
              child: Text(
                brand.label,
                textAlign: TextAlign.center,
                style: context.wm.text.button.copyWith(
                  color: enabled ? colors.onWalletButton : colors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WmWalletGlyph extends StatelessWidget {
  const WmWalletGlyph({super.key, this.muted = false});

  final bool muted;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: const Size(26, 20),
      painter: _GlyphPainter(muted ? context.wm.colors.borderStrong : null),
    ),
  );
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.muted);

  final Color? muted;

  static const _stripes = [
    Color(0xFF34A853),
    Color(0xFFFBBC04),
    Color(0xFFEA4335),
    Color(0xFF4285F4),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    const radius = Radius.circular(5);
    canvas.clipRRect(RRect.fromRectAndRadius(Offset.zero & size, radius));
    final step = size.height / 5;
    for (final (i, stripe) in _stripes.indexed) {
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(0, step * i, size.width, size.height),
          topLeft: radius,
          topRight: radius,
        ),
        Paint()..color = muted?.withValues(alpha: 0.4 + i * 0.2) ?? stripe,
      );
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) => old.muted != muted;
}
