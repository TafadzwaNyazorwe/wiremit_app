import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

void main() => runApp(const PreviewApp());

class PreviewApp extends StatelessWidget {
  const PreviewApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: WmTheme.light,
    darkTheme: WmTheme.dark,
    home: const PreviewPage(),
  );
}

class PreviewPage extends StatelessWidget {
  const PreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(WmSpace.screen),
          children: [
            const WmAvatar(initials: 'RM'),
            const SizedBox(height: WmSpace.lg),
            WmSurface(
              child: WmAmount('USD 1,240.50', style: context.wm.text.display),
            ),
            const SizedBox(height: WmSpace.lg),
            const Wrap(
              spacing: WmSpace.sm,
              runSpacing: WmSpace.sm,
              children: [
                WmStatusChip(label: 'Paid', tone: WmTone.success),
                WmStatusChip(label: 'Pending', tone: WmTone.warning),
                WmStatusChip(label: 'Failed', tone: WmTone.error),
              ],
            ),
            const SizedBox(height: WmSpace.lg),
            WmButton.primary(
              label: 'Primary',
              onPressed: () => debugPrint('Primary tapped'),
            ),
            const SizedBox(height: WmSpace.sm),
            WmButton.secondary(
              label: 'Secondary',
              onPressed: () => debugPrint('Secondary tapped'),
            ),
            const SizedBox(height: WmSpace.sm),
            const WmButton.primary(label: 'Disabled', onPressed: null),
            const SizedBox(height: WmSpace.lg),
            Wrap(
              spacing: WmSpace.lg,
              runSpacing: WmSpace.lg,
              children: [for (final icon in WmIcons.values) WmIcon(icon)],
            ),
          ],
        ),
      ),
    );
  }
}
