import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wm_ui/wm_ui.dart';

void main() {
  final style = WmType(WmColors.light).display;

  double width(String text) =>
      WmAmountLayout.of(text, style, TextScaler.noScaling).size.width;

  test('amounts with the same number of digits have the same width', () {
    expect(width('USD 1,111.11'), width('USD 8,888.88'));
    expect(width('USD 1,240.50'), width('USD 9,047.36'));
  });

  test('plain Poppins text does not line up, which is why this exists', () {
    double plain(String text) => (TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout()).width;
    expect(plain('1111'), lessThan(plain('8888')));
  });
}
