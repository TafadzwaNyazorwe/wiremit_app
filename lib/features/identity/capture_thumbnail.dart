import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/providers.dart';
import '../../core/secure_capture_store.dart';
import '../../core/validators.dart';

final captureBytesProvider = FutureProvider.autoDispose
    .family<Uint8List, CaptureRef>(
      (ref, capture) => ref.watch(captureStoreProvider).read(capture),
    );

class CaptureThumbnail extends ConsumerWidget {
  const CaptureThumbnail({
    super.key,
    required this.capture,
    required this.label,
    this.decodeWidth = 800,
  });

  final CaptureRef capture;
  final String label;
  final int decodeWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (capture.format == CaptureFormat.pdf) {
      return Semantics(
        label: '$label, PDF file',
        child: const Center(child: WmIcon(WmIcons.file)),
      );
    }
    return ref
        .watch(captureBytesProvider(capture))
        .when(
          data: (bytes) => Image.memory(
            bytes,
            fit: BoxFit.cover,
            cacheWidth: decodeWidth,
            gaplessPlayback: true,
            semanticLabel: label,
            errorBuilder: (context, error, stack) =>
                const Center(child: WmIcon(WmIcons.alert)),
          ),
          error: (error, stack) => const Center(child: WmIcon(WmIcons.alert)),
          loading: () => const WmSkeleton(
            height: double.infinity,
            radius: BorderRadius.zero,
          ),
        );
  }
}
