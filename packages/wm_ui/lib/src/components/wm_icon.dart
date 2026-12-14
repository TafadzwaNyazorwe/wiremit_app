import 'package:flutter/widgets.dart';

import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';

enum WmIcons {
  back('M 15 5 L 8 12 L 15 19'),
  close('M 6 6 L 18 18 M 18 6 L 6 18'),
  chevronRight('M 9 5 L 16 12 L 9 19'),
  check('M 5 12.5 L 10 17.5 L 19 7.5'),
  home(
    'M 4 11 L 12 4 L 20 11 M 6 9.5 L 6 20 L 18 20 L 18 9.5 M 10 20 L 10 14 L 14 14 L 14 20',
  ),
  card('R 3 5 18 14 2.5 M 3 10 L 21 10 M 7 15 L 10 15'),
  activity(
    'M 4 8 L 19 8 M 15.5 4.5 L 19 8 L 15.5 11.5 M 20 16 L 5 16 M 8.5 12.5 L 5 16 L 8.5 19.5',
  ),
  user(
    'O 12 8 4 M 4.5 20 C 5.5 16.2 8.4 14.5 12 14.5 C 15.6 14.5 18.5 16.2 19.5 20',
  ),
  bell(
    'M 6 16.5 L 6 11 C 6 7.5 8.5 5 12 5 C 15.5 5 18 7.5 18 11 L 18 16.5 L 19.5 18 L 4.5 18 Z M 10 20.5 L 14 20.5 M 12 3 L 12 5',
  ),
  eye(
    'M 2.5 12 C 5 7.5 8.2 5.5 12 5.5 C 15.8 5.5 19 7.5 21.5 12 C 19 16.5 15.8 18.5 12 18.5 C 8.2 18.5 5 16.5 2.5 12 Z O 12 12 3',
  ),
  eyeOff(
    'M 2.5 12 C 5 7.5 8.2 5.5 12 5.5 C 15.8 5.5 19 7.5 21.5 12 C 19 16.5 15.8 18.5 12 18.5 C 8.2 18.5 5 16.5 2.5 12 Z O 12 12 3 M 4 4 L 20 20',
  ),
  shield(
    'M 12 3 L 19.5 6 L 19.5 11.5 C 19.5 16 16.5 19.5 12 21 C 7.5 19.5 4.5 16 4.5 11.5 L 4.5 6 Z M 8.5 12 L 11 14.5 L 15.5 9.5',
  ),
  snowflake(
    'M 12 3 L 12 21 M 4.2 7.5 L 19.8 16.5 M 19.8 7.5 L 4.2 16.5 M 9.5 4.5 L 12 7 L 14.5 4.5 M 9.5 19.5 L 12 17 L 14.5 19.5',
  ),
  limits(
    'M 4 8 L 12 8 M 17 8 L 20 8 O 14.5 8 2.5 M 4 16 L 7 16 M 12 16 L 20 16 O 9.5 16 2.5',
  ),
  lock(
    'R 5 10.5 14 10 2.5 M 8 10.5 L 8 8 C 8 5.5 9.7 4 12 4 C 14.3 4 16 5.5 16 8 L 16 10.5 M 12 14.5 L 12 16.5',
  ),
  camera('R 3 7 18 13 2.5 O 12 13.5 3.5 M 8.5 7 L 10 4.5 L 14 4.5 L 15.5 7'),
  flash('M 13 3 L 5.5 13.5 L 11.5 13.5 L 10.5 21 L 18.5 10.5 L 12.5 10.5 Z'),
  file(
    'M 6 3 L 14 3 L 19 8 L 19 21 L 6 21 Z M 14 3 L 14 8 L 19 8 M 9 13 L 16 13 M 9 17 L 14 17',
  ),
  alert('O 12 12 9 M 12 7.5 L 12 13 M 12 16 L 12 16.4'),
  grid(
    'R 4 4 6.5 6.5 1.5 R 13.5 4 6.5 6.5 1.5 R 4 13.5 6.5 6.5 1.5 R 13.5 13.5 6.5 6.5 1.5',
  ),
  tools(
    'M 4 8 L 5.5 8 M 10.5 8 L 20 8 O 8 8 2.5 M 4 16 L 13.5 16 M 18.5 16 L 20 16 O 16 16 2.5',
  ),
  wallet(
    'M 18 9 L 18 5.5 L 5.5 5.5 C 4 5.5 3 6.3 3 7.3 C 3 8.3 4 9 5.5 9 L 21 9 L 21 20 L 5.5 20 C 4 20 3 19 3 17.5 L 3 7.3 M 16.5 14.5 L 17 14.5',
  ),
  face(
    'O 12 12 9 M 9 9.5 L 9 10 M 15 9.5 L 15 10 M 8.5 14.5 C 9.5 16 10.7 16.5 12 16.5 C 13.3 16.5 14.5 16 15.5 14.5',
  ),
  clock('O 12 12 9 M 12 7 L 12 12 L 15.5 14');

  const WmIcons(this.data);

  final String data;
}

class WmIcon extends StatelessWidget {
  const WmIcon(this.icon, {super.key, this.color, this.size = WmSize.icon});

  final WmIcons icon;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _IconPainter(icon, color ?? context.wm.colors.textPrimary),
    ),
  );
}

class _IconPainter extends CustomPainter {
  const _IconPainter(this.icon, this.color);

  static final Map<WmIcons, Path> _paths = {};

  final WmIcons icon;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _paths.putIfAbsent(icon, () => _parse(icon.data));
    final scale = size.width / 24;
    canvas.scale(scale);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = WmSize.iconStroke / scale
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  static Path _parse(String data) {
    final tokens = data.split(' ');
    final path = Path();
    var i = 0;
    double next() => double.parse(tokens[i++]);
    while (i < tokens.length) {
      switch (tokens[i++]) {
        case 'M':
          path.moveTo(next(), next());
        case 'L':
          path.lineTo(next(), next());
        case 'C':
          path.cubicTo(next(), next(), next(), next(), next(), next());
        case 'O':
          path.addOval(
            Rect.fromCircle(center: Offset(next(), next()), radius: next()),
          );
        case 'R':
          path.addRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(next(), next(), next(), next()),
              Radius.circular(next()),
            ),
          );
        case 'Z':
          path.close();
      }
    }
    return path;
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.icon != icon || old.color != color;
}
