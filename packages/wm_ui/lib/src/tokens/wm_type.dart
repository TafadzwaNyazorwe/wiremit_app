import 'package:flutter/widgets.dart';

import 'wm_colors.dart';

@immutable
class WmType {
  WmType(WmColors colors)
    : display = _style(32, 40, FontWeight.w600, colors.textPrimary),
      title = _style(22, 28, FontWeight.w600, colors.textPrimary),
      heading = _style(17, 24, FontWeight.w500, colors.textPrimary),
      body = _style(15, 22, FontWeight.w400, colors.textPrimary),
      caption = _style(13, 18, FontWeight.w400, colors.textSecondary),
      button = _style(15, 20, FontWeight.w600, colors.textPrimary);

  static const fontFamily = 'packages/wm_ui/Poppins';

  final TextStyle display;
  final TextStyle title;
  final TextStyle heading;
  final TextStyle body;
  final TextStyle caption;
  final TextStyle button;

  static TextStyle _style(
    double size,
    double lineHeight,
    FontWeight weight,
    Color color,
  ) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      color: color,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    );
  }
}
