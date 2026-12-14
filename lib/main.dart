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
    final colors = context.wm.colors;
    final text = context.wm.text;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(WmSpace.screen),
          children: [
            Text('Display', style: text.display),
            Text('Title', style: text.title),
            Text('Heading', style: text.heading),
            Text('Body', style: text.body),
            Text('Caption', style: text.caption),
            const SizedBox(height: WmSpace.xl),
            for (final (name, color) in [
              ('primary', colors.primary),
              ('primaryInk', colors.primaryInk),
              ('primarySoft', colors.primarySoft),
              ('surface', colors.surface),
              ('textPrimary', colors.textPrimary),
              ('warning', colors.warning),
              ('error', colors.error),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: WmSpace.sm),
                child: Row(
                  children: [
                    Container(
                      width: WmSize.touch,
                      height: WmSize.touch,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: WmRadius.input,
                        border: Border.all(color: colors.border),
                      ),
                    ),
                    const SizedBox(width: WmSpace.md),
                    Text(name, style: text.body),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
