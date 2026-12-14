import 'package:flutter/material.dart';

import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';

Future<T?> showWmSheet<T>(
  BuildContext context, {
  required String title,
  required List<Widget> Function(BuildContext context) children,
}) {
  final colors = context.wm.colors;
  final duration = WmMotion.of(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: colors.surface,
    barrierColor: colors.scrim,
    sheetAnimationStyle: AnimationStyle(
      duration: duration,
      reverseDuration: duration,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: WmRadius.card.topLeft),
    ),
    builder: (context) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          WmSpace.screen,
          WmSpace.xl,
          WmSpace.screen,
          WmSpace.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: context.wm.text.title),
            ),
            const SizedBox(height: WmSpace.md),
            ...children(context),
          ],
        ),
      ),
    ),
  );
}
