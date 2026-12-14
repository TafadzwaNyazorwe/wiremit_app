import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

import 'features/gallery/gallery_screen.dart';

void main() => runApp(const PreviewApp());

class PreviewApp extends StatelessWidget {
  const PreviewApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: WmTheme.light,
    darkTheme: WmTheme.dark,
    home: const GalleryScreen(),
  );
}
