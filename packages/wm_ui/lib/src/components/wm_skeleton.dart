import 'package:flutter/widgets.dart';

import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';

class WmSkeletonGroup extends StatefulWidget {
  const WmSkeletonGroup({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  State<WmSkeletonGroup> createState() => _WmSkeletonGroupState();
}

class _WmSkeletonGroupState extends State<WmSkeletonGroup>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.5,
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (WmMotion.reduced(context)) {
      _controller.value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.label,
    liveRegion: true,
    excludeSemantics: true,
    child: FadeTransition(opacity: _controller, child: widget.child),
  );
}

class WmSkeleton extends StatelessWidget {
  const WmSkeleton({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.radius = WmRadius.input,
  });

  const WmSkeleton.circle({super.key, double size = WmSize.avatar})
    : width = size,
      height = size,
      radius = WmRadius.pill;

  final double width;
  final double height;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: context.wm.colors.border,
      borderRadius: radius,
    ),
  );
}
