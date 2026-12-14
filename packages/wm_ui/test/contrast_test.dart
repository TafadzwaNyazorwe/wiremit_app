import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wm_ui/wm_ui.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
}

void main() {
  const themes = {'light': WmColors.light, 'dark': WmColors.dark};

  for (final MapEntry(key: name, value: c) in themes.entries) {
    final textPairs = <String, (Color, Color)>{
      for (final (surface, fill) in [
        ('background', c.background),
        ('surface', c.surface),
        ('surfaceMuted', c.surfaceMuted),
      ]) ...{
        'textPrimary on $surface': (c.textPrimary, fill),
        'textSecondary on $surface': (c.textSecondary, fill),
        'primaryInk on $surface': (c.primaryInk, fill),
        'error on $surface': (c.error, fill),
      },
      'textPrimary on primarySoft': (c.textPrimary, c.primarySoft),
      'primaryInk on primarySoft': (c.primaryInk, c.primarySoft),
      'onPrimary on primary': (c.onPrimary, c.primary),
      'onPrimary on primaryPressed': (c.onPrimary, c.primaryPressed),
      'onCardFace on cardFace': (c.onCardFace, c.cardFace),
      'onCardFace on cardFaceAccent': (c.onCardFace, c.cardFaceAccent),
      'onCardFaceMuted on cardFace': (c.onCardFaceMuted, c.cardFace),
      'onCardFaceMuted on cardFaceAccent': (
        c.onCardFaceMuted,
        c.cardFaceAccent,
      ),
      'onWalletButton on walletButton': (c.onWalletButton, c.walletButton),
      for (final tone in WmTone.values)
        '${tone.name} chip': (tone.ink(c), tone.fill(c)),
      for (final tone in WmTone.values.where((t) => t != WmTone.accent)) ...{
        'textPrimary on ${tone.name} fill': (c.textPrimary, tone.fill(c)),
        'primaryInk on ${tone.name} fill': (c.primaryInk, tone.fill(c)),
      },
    };

    for (final MapEntry(key: pair, value: colors) in textPairs.entries) {
      test('$name: $pair meets 4.5:1', () {
        expect(contrast(colors.$1, colors.$2), greaterThanOrEqualTo(4.5));
      });
    }

    for (final (label, fill) in [
      ('background', c.background),
      ('surface', c.surface),
    ]) {
      test('$name: control outline on $label meets 3:1', () {
        expect(contrast(c.borderStrong, fill), greaterThanOrEqualTo(3));
      });
    }
  }
}
