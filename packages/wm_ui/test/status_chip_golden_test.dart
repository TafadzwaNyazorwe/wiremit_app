import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wm_ui/wm_ui.dart';

void main() {
  for (final (name, theme) in [
    ('light', WmTheme.light),
    ('dark', WmTheme.dark),
  ]) {
    testWidgets('status chip, $name', (tester) async {
      tester.view.physicalSize = const Size(360, 160);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          home: const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(WmSpace.screen),
              child: Wrap(
                spacing: WmSpace.sm,
                runSpacing: WmSpace.sm,
                children: [
                  WmStatusChip(label: 'Pending', tone: WmTone.warning),
                  WmStatusChip(label: 'Paid', tone: WmTone.success),
                  WmStatusChip(label: 'Failed', tone: WmTone.error),
                  WmStatusChip(label: 'Cancelled', tone: WmTone.neutral),
                  WmStatusChip(
                    label: 'In Google Wallet',
                    tone: WmTone.success,
                    icon: WmIcons.check,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/status_chip_$name.png'),
      );
    });
  }
}
