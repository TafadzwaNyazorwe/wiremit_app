import 'package:flutter/widgets.dart';

@immutable
class WmColors {
  const WmColors({
    required this.primary,
    required this.primaryPressed,
    required this.onPrimary,
    required this.primaryInk,
    required this.primarySoft,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.borderStrong,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.error,
    required this.errorSoft,
    required this.cardFace,
    required this.cardFaceAccent,
    required this.onCardFace,
    required this.onCardFaceMuted,
    required this.walletButton,
    required this.walletButtonPressed,
    required this.walletButtonBorder,
    required this.onWalletButton,
    required this.scrim,
  });

  final Color primary;
  final Color primaryPressed;
  final Color onPrimary;
  final Color primaryInk;
  final Color primarySoft;
  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color borderStrong;
  final Color success;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color error;
  final Color errorSoft;
  final Color cardFace;
  final Color cardFaceAccent;
  final Color onCardFace;
  final Color onCardFaceMuted;
  final Color walletButton;
  final Color walletButtonPressed;
  final Color walletButtonBorder;
  final Color onWalletButton;
  final Color scrim;

  static const transparent = Color(0x00000000);

  static const light = WmColors(
    primary: Color(0xFF17CF17),
    primaryPressed: Color(0xFF14B514),
    onPrimary: Color(0xFF022731),
    primaryInk: Color(0xFF1B7430),
    primarySoft: Color(0xFFEAF8EA),
    background: Color(0xFFFAF8F5),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF3F0EA),
    textPrimary: Color(0xFF022731),
    textSecondary: Color(0xFF4A6068),
    border: Color(0xFFE0DCD4),
    borderStrong: Color(0xFF74868C),
    success: Color(0xFF1B6A2F),
    successSoft: Color(0xFFDDF3DF),
    warning: Color(0xFF7A4A00),
    warningSoft: Color(0xFFFDEFD3),
    error: Color(0xFFB81C1C),
    errorSoft: Color(0xFFFDE9E7),
    cardFace: Color(0xFF022731),
    cardFaceAccent: Color(0xFF0B4F4A),
    onCardFace: Color(0xFFFFFFFF),
    onCardFaceMuted: Color(0xFFCFE3E0),
    walletButton: Color(0xFF000000),
    walletButtonPressed: Color(0xFF2B2B2B),
    walletButtonBorder: Color(0xFF747775),
    onWalletButton: Color(0xFFFFFFFF),
    scrim: Color(0x99022731),
  );

  static const dark = WmColors(
    primary: Color(0xFF17CF17),
    primaryPressed: Color(0xFF14B514),
    onPrimary: Color(0xFF022731),
    primaryInk: Color(0xFF3DDC3D),
    primarySoft: Color(0xFF0B3F3A),
    background: Color(0xFF021A21),
    surface: Color(0xFF022731),
    surfaceMuted: Color(0xFF0A3540),
    textPrimary: Color(0xFFF4F8F7),
    textSecondary: Color(0xFFA9C0C4),
    border: Color(0xFF17424D),
    borderStrong: Color(0xFF6F8D94),
    success: Color(0xFF7FE08A),
    successSoft: Color(0xFF0D4023),
    warning: Color(0xFFF7C463),
    warningSoft: Color(0xFF43310C),
    error: Color(0xFFFFB1AA),
    errorSoft: Color(0xFF512020),
    cardFace: Color(0xFF0B4450),
    cardFaceAccent: Color(0xFF126155),
    onCardFace: Color(0xFFFFFFFF),
    onCardFaceMuted: Color(0xFFCFE3E0),
    walletButton: Color(0xFF000000),
    walletButtonPressed: Color(0xFF2B2B2B),
    walletButtonBorder: Color(0xFF747775),
    onWalletButton: Color(0xFFFFFFFF),
    scrim: Color(0xB3000000),
  );
}
