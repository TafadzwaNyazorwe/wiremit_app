import 'package:flutter/widgets.dart';

abstract final class WmSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double screen = 20;
}

abstract final class WmRadius {
  static const input = BorderRadius.all(Radius.circular(8));
  static const card = BorderRadius.all(Radius.circular(12));
  static const pill = BorderRadius.all(Radius.circular(999));
}

abstract final class WmSize {
  static const double touch = 48;
  static const double button = 52;
  static const double icon = 24;
  static const double iconSmall = 16;
  static const double iconStroke = 1.5;
  static const double avatar = 40;
}

abstract final class WmMotion {
  static const duration = Duration(milliseconds: 200);
  static const curve = Curves.easeOut;

  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  static Duration of(BuildContext context) =>
      reduced(context) ? Duration.zero : duration;
}

abstract final class WmScale {
  static double of(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(16) / 16;

  static bool isLarge(BuildContext context) => of(context) > 1.3;
}
