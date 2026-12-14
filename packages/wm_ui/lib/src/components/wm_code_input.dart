import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens/wm_colors.dart';
import '../tokens/wm_layout.dart';
import '../tokens/wm_theme.dart';

class WmCodeInput extends StatefulWidget {
  const WmCodeInput({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.length = 6,
    this.error,
    this.enabled = true,
    this.autofocus = false,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final int length;
  final String? error;
  final bool enabled;
  final bool autofocus;

  @override
  State<WmCodeInput> createState() => _WmCodeInputState();
}

class _WmCodeInputState extends State<WmCodeInput> {
  late final _controller = TextEditingController(text: widget.value);
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChanged);
  }

  void _onFocusChanged() => setState(() {});

  @override
  void didUpdateWidget(WmCodeInput old) {
    super.didUpdateWidget(old);
    if (_controller.text != widget.value) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.wm.colors;
    final type = context.wm.text;
    final error = widget.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            widget.label,
            style: type.caption.copyWith(color: colors.textPrimary),
          ),
        ),
        const SizedBox(height: WmSpace.sm),
        Stack(
          children: [
            ExcludeSemantics(
              child: Row(
                children: [
                  for (var i = 0; i < widget.length; i++) ...[
                    if (i > 0) const SizedBox(width: WmSpace.xs),
                    Expanded(child: _box(i)),
                  ],
                ],
              ),
            ),
            Positioned.fill(
              child: Semantics(
                label: error == null ? widget.label : '${widget.label}. $error',
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  enabled: widget.enabled,
                  autofocus: widget.autofocus,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(widget.length),
                  ],
                  showCursor: false,
                  enableInteractiveSelection: false,
                  style: type.caption.copyWith(color: WmColors.transparent),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: widget.onChanged,
                ),
              ),
            ),
          ],
        ),
        if (error != null) ...[
          const SizedBox(height: WmSpace.sm),
          Semantics(
            liveRegion: true,
            child: Text(
              error,
              style: type.caption.copyWith(color: colors.error),
            ),
          ),
        ],
      ],
    );
  }

  Widget _box(int index) {
    final colors = context.wm.colors;
    final filled = index < widget.value.length;
    final active =
        widget.enabled && _focus.hasFocus && index == widget.value.length;
    final line = widget.error != null
        ? colors.error
        : active
        ? colors.primaryInk
        : filled
        ? colors.textPrimary
        : colors.borderStrong;
    return AnimatedContainer(
      duration: WmMotion.of(context),
      curve: WmMotion.curve,
      constraints: const BoxConstraints(minHeight: 56),
      decoration: BoxDecoration(
        color: widget.enabled ? colors.surface : colors.surfaceMuted,
        borderRadius: WmRadius.input,
        border: Border.all(color: line, width: active ? 2 : 1),
      ),
      child: Center(
        heightFactor: 1,
        child: Text(
          filled ? widget.value[index] : '',
          style: context.wm.text.title,
        ),
      ),
    );
  }
}
