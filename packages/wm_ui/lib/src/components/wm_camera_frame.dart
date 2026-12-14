import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';

class WmDocumentFrame extends StatelessWidget {
  const WmDocumentFrame({
    super.key,
    required this.child,
    this.captured = false,
    this.aspectRatio = 4 / 3,
  });

  final Widget child;
  final bool captured;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final colors = context.wm.colors;
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: ClipRRect(
        borderRadius: WmRadius.card,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: colors.surfaceMuted, child: child),
            IgnorePointer(
              child: CustomPaint(
                painter: _CornerPainter(
                  captured ? colors.success : colors.textPrimary,
                  colors.surface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  const _CornerPainter(this.color, this.halo);

  static const _inset = WmSpace.lg;
  static const _arm = 28.0;

  final Color color;
  final Color halo;

  @override
  void paint(Canvas canvas, Size size) {
    final r = (Offset.zero & size).deflate(_inset);
    final path = Path()
      ..moveTo(r.left, r.top + _arm)
      ..lineTo(r.left, r.top)
      ..lineTo(r.left + _arm, r.top)
      ..moveTo(r.right - _arm, r.top)
      ..lineTo(r.right, r.top)
      ..lineTo(r.right, r.top + _arm)
      ..moveTo(r.right, r.bottom - _arm)
      ..lineTo(r.right, r.bottom)
      ..lineTo(r.right - _arm, r.bottom)
      ..moveTo(r.left + _arm, r.bottom)
      ..lineTo(r.left, r.bottom)
      ..lineTo(r.left, r.bottom - _arm);
    for (final (ink, width) in [(halo, 6.0), (color, 3.0)]) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = ink
          ..strokeWidth = width,
      );
    }
  }

  @override
  bool shouldRepaint(_CornerPainter old) =>
      old.color != color || old.halo != halo;
}

class WmFaceFrame extends StatelessWidget {
  const WmFaceFrame({
    super.key,
    required this.child,
    required this.progress,
    this.failed = false,
    this.width = 220,
  });

  final Widget child;
  final double progress;
  final bool failed;
  final double width;

  @override
  Widget build(BuildContext context) {
    final colors = context.wm.colors;
    return SizedBox(
      width: width,
      height: width * 1.27,
      child: CustomPaint(
        foregroundPainter: _OvalPainter(
          progress.clamp(0, 1),
          colors.border,
          failed ? colors.error : colors.primaryInk,
        ),
        child: Padding(
          padding: const EdgeInsets.all(WmSpace.md),
          child: ClipOval(
            child: ColoredBox(
              color: colors.surfaceMuted,
              child: SizedBox.expand(child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class _OvalPainter extends CustomPainter {
  const _OvalPainter(this.progress, this.track, this.active);

  final double progress;
  final Color track;
  final Color active;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(3);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawOval(rect, paint..color = track);
    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        paint..color = active,
      );
    }
  }

  @override
  bool shouldRepaint(_OvalPainter old) =>
      old.progress != progress || old.track != track || old.active != active;
}
