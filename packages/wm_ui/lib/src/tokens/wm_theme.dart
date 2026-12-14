import 'package:flutter/material.dart';

import 'wm_colors.dart';
import 'wm_type.dart';

@immutable
class WmTheme extends ThemeExtension<WmTheme> {
  WmTheme(this.colors) : text = WmType(colors);

  final WmColors colors;
  final WmType text;

  static final light = _build(WmColors.light, Brightness.light);
  static final dark = _build(WmColors.dark, Brightness.dark);

  static ThemeData _build(WmColors colors, Brightness brightness) {
    return ThemeData(
      brightness: brightness,
      fontFamily: WmType.fontFamily,
      scaffoldBackgroundColor: colors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.primary,
        brightness: brightness,
        primary: colors.primary,
        onPrimary: colors.onPrimary,
        surface: colors.surface,
        onSurface: colors.textPrimary,
        error: colors.error,
      ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: WmColors.transparent,
      extensions: [WmTheme(colors)],
    );
  }

  @override
  WmTheme copyWith({WmColors? colors}) => WmTheme(colors ?? this.colors);

  @override
  WmTheme lerp(WmTheme? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

extension WmThemeContext on BuildContext {
  WmTheme get wm => Theme.of(this).extension<WmTheme>()!;
}
