import 'package:flutter/widgets.dart';

import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';

class WmAvatar extends StatelessWidget {
  const WmAvatar({super.key, required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    final colors = context.wm.colors;
    return ExcludeSemantics(
      child: Container(
        width: WmSize.avatar,
        height: WmSize.avatar,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.primarySoft,
          shape: BoxShape.circle,
        ),
        child: Text(
          initials,
          textScaler: TextScaler.noScaling,
          style: context.wm.text.caption.copyWith(
            color: colors.primaryInk,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
