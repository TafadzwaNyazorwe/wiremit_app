import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import 'preferences.dart';
import 'shell.dart';

class WiremitApp extends ConsumerWidget {
  const WiremitApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Wiremit',
      debugShowCheckedModeBanner: false,
      theme: WmTheme.light,
      darkTheme: WmTheme.dark,
      themeMode: ref.watch(preferencesProvider.select((p) => p.themeMode)),
      themeAnimationDuration: WmMotion.duration,
      themeAnimationCurve: WmMotion.curve,
      builder: (context, child) {
        final dark = Theme.of(context).brightness == Brightness.dark;
        final style = dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: style.copyWith(
            statusBarColor: WmColors.transparent,
            systemNavigationBarColor: WmColors.transparent,
          ),
          child: child!,
        );
      },
      home: const Shell(),
    );
  }
}
