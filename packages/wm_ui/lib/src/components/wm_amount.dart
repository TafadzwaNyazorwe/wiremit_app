import 'dart:math' as math;

import 'package:flutter/widgets.dart';

class WmAmount extends StatelessWidget {
  const WmAmount(
    this.text, {
    super.key,
    required this.style,
    this.semanticLabel,
    this.alignment = Alignment.centerLeft,
  });

  final String text;
  final TextStyle style;
  final String? semanticLabel;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final layout = WmAmountLayout.of(
      text,
      style,
      MediaQuery.textScalerOf(context),
    );
    return Semantics(
      label: semanticLabel ?? text,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alignment,
        child: CustomPaint(size: layout.size, painter: _AmountPainter(layout)),
      ),
    );
  }
}

class _DigitMetrics {
  _DigitMetrics(this.style, this.scaler) {
    for (var digit = 0; digit < 10; digit++) {
      cell = math.max(cell, run('$digit').width);
    }
  }

  static final Map<(TextStyle, TextScaler), _DigitMetrics> _cache = {};

  static _DigitMetrics of(TextStyle style, TextScaler scaler) {
    if (_cache.length > 32) _cache.clear();
    return _cache.putIfAbsent((
      style,
      scaler,
    ), () => _DigitMetrics(style, scaler));
  }

  final TextStyle style;
  final TextScaler scaler;
  final Map<String, TextPainter> _runs = {};
  double cell = 0;

  TextPainter run(String text) => _runs.putIfAbsent(
    text,
    () => TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout(),
  );
}

class WmAmountLayout {
  WmAmountLayout._(this._glyphs, this.size);

  factory WmAmountLayout.of(String text, TextStyle style, TextScaler scaler) {
    final metrics = _DigitMetrics.of(style, scaler);
    final glyphs = <(TextPainter, double)>[];
    var x = 0.0;
    var height = 0.0;
    for (final match in _pattern.allMatches(text)) {
      final value = match[0]!;
      final painter = metrics.run(value);
      final isDigit = value.length == 1 && int.tryParse(value) != null;
      final advance = isDigit ? metrics.cell : painter.width;
      glyphs.add((painter, x + (advance - painter.width) / 2));
      x += advance;
      height = math.max(height, painter.height);
    }
    return WmAmountLayout._(glyphs, Size(x, height));
  }

  static final _pattern = RegExp(r'\d|\D+');

  final List<(TextPainter, double)> _glyphs;
  final Size size;
}

class _AmountPainter extends CustomPainter {
  const _AmountPainter(this.layout);

  final WmAmountLayout layout;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (painter, x) in layout._glyphs) {
      painter.paint(canvas, Offset(x, 0));
    }
  }

  @override
  bool shouldRepaint(_AmountPainter old) => old.layout != layout;
}
