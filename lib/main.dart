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

class PreviewPage extends StatefulWidget {
  const PreviewPage({super.key});

  @override
  State<PreviewPage> createState() => _PreviewPageState();
}

class _PreviewPageState extends State<PreviewPage> {
  bool _online = true;
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(WmSpace.screen),
          children: [
            const WmPaymentCard(
              holder: 'Rudo Moyo',
              number: '\u2022\u2022\u2022\u2022 4417',
              expiry: '08/29',
              semanticLabel: 'Sample card',
            ),
            const SizedBox(height: WmSpace.lg),
            WmSegmentedControl(
              semanticLabel: 'Filter',
              options: const {'all': 'All', 'in': 'Money in'},
              selected: _filter,
              onChanged: (value) => setState(() => _filter = value),
            ),
            WmSwitchRow(
              label: 'Online payments',
              value: _online,
              onChanged: (value) => setState(() => _online = value),
            ),
            const WmListRow(
              title: 'Tariro M.',
              subtitle: 'Today, 08:12',
              leading: WmAvatar(initials: 'TM'),
            ),
            const SizedBox(height: WmSpace.lg),
            WmButton.secondary(
              label: 'Open a panel',
              onPressed: () => showWmSheet<void>(
                context,
                title: 'A panel',
                children: (context) => const [
                  WmMessage(
                    icon: WmIcons.bell,
                    title: 'Hello',
                    body: 'This slides up from the bottom.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
