import 'package:flutter/widgets.dart';

import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';
import 'wm_icon.dart';
import 'wm_status_chip.dart';

class WmIconBadge extends StatelessWidget {
  const WmIconBadge({
    super.key,
    required this.icon,
    required this.tone,
    this.size = 72,
  });

  final WmIcons icon;
  final WmTone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.wm.colors;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tone.fill(colors),
        shape: BoxShape.circle,
      ),
      child: WmIcon(icon, color: tone.ink(colors), size: size * 0.45),
    );
  }
}

class WmMessage extends StatelessWidget {
  const WmMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.tone = WmTone.neutral,
    this.actions = const [],
  });

  final WmIcons icon;
  final String title;
  final String body;
  final WmTone tone;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final type = context.wm.text;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WmIconBadge(icon: icon, tone: tone),
        const SizedBox(height: WmSpace.lg),
        Semantics(
          header: true,
          child: Text(title, style: type.title, textAlign: TextAlign.center),
        ),
        const SizedBox(height: WmSpace.sm),
        Text(
          body,
          textAlign: TextAlign.center,
          style: type.body.copyWith(color: context.wm.colors.textSecondary),
        ),
        if (actions.isNotEmpty) const SizedBox(height: WmSpace.xl),
        for (final (index, action) in actions.indexed) ...[
          if (index > 0) const SizedBox(height: WmSpace.sm),
          action,
        ],
      ],
    );
  }
}

class WmBanner extends StatelessWidget {
  const WmBanner({
    super.key,
    required this.icon,
    required this.message,
    required this.tone,
    this.action,
  });

  final WmIcons icon;
  final String message;
  final WmTone tone;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.wm.colors;
    final large = WmScale.isLarge(context);
    final text = Text(
      message,
      style: context.wm.text.body.copyWith(color: colors.textPrimary),
    );
    return Semantics(
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: WmSpace.lg,
          vertical: WmSpace.sm,
        ),
        constraints: const BoxConstraints(minHeight: 64),
        decoration: BoxDecoration(
          color: tone.fill(colors),
          borderRadius: WmRadius.card,
        ),
        child: Row(
          children: [
            WmIcon(icon, color: tone.ink(colors)),
            const SizedBox(width: WmSpace.md),
            Expanded(
              child: large
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [text, ?action],
                    )
                  : text,
            ),
            if (!large && action != null) ...[
              const SizedBox(width: WmSpace.sm),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
