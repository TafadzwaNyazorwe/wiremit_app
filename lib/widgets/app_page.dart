import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.children,
    this.onBack,
    this.onClose,
    this.bottom = const [],
    this.centered = false,
  });

  final String title;
  final List<Widget> children;
  final VoidCallback? onBack;
  final VoidCallback? onClose;
  final List<Widget> bottom;
  final bool centered;

  static const _minPinnedHeight = 480.0;

  @override
  Widget build(BuildContext context) {
    final actions = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, action) in bottom.indexed) ...[
          if (index > 0) const SizedBox(height: WmSpace.sm),
          action,
        ],
      ],
    );
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final inline =
                WmScale.isLarge(context) ||
                constraints.maxHeight < _minPinnedHeight;
            return Column(
              children: [
                WmAppBar(title: title, onBack: onBack, onClose: onClose),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, body) => SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        WmSpace.screen,
                        WmSpace.sm,
                        WmSpace.screen,
                        WmSpace.xl,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: centered
                              ? (body.maxHeight - WmSpace.xxl).clamp(
                                  0,
                                  double.infinity,
                                )
                              : 0,
                        ),
                        child: Column(
                          mainAxisAlignment: centered
                              ? MainAxisAlignment.center
                              : MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ...children,
                            if (inline && bottom.isNotEmpty) ...[
                              const SizedBox(height: WmSpace.xl),
                              actions,
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (!inline && bottom.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      WmSpace.screen,
                      WmSpace.sm,
                      WmSpace.screen,
                      WmSpace.lg,
                    ),
                    child: actions,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
