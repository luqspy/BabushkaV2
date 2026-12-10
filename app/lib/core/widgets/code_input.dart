import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// Six large digit boxes for SMS and pairing codes. One real text field sits
/// underneath, so the number keyboard, paste, SMS autofill, backspace and
/// screen readers all work as usual; the boxes only draw what was typed.
class CodeInput extends StatefulWidget {
  const CodeInput({
    super.key,
    required this.controller,
    required this.label,
    this.onCompleted,
    this.autofocus = true,
    this.errorText,
  });

  final TextEditingController controller;
  final String label;
  final ValueChanged<String>? onCompleted;
  final bool autofocus;
  final String? errorText;

  static const length = 6;

  @override
  State<CodeInput> createState() => _CodeInputState();
}

class _CodeInputState extends State<CodeInput> {
  final _focus = FocusNode();
  late String _last;

  @override
  void initState() {
    super.initState();
    _last = widget.controller.text;
    widget.controller.addListener(_changed);
    _focus.addListener(_redraw);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _focus.dispose();
    super.dispose();
  }

  void _redraw() => setState(() {});

  /// Submits once when the sixth digit arrives (typed, pasted or autofilled).
  void _changed() {
    final value = widget.controller.text;
    if (value == _last) return;
    _last = value;
    setState(() {});
    if (value.length == CodeInput.length) widget.onCompleted?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = BabushkaColors.of(context);
    final text = Theme.of(context).textTheme;
    final value = widget.controller.text;
    final hasError = widget.errorText != null;

    Widget box(int i) {
      final filled = i < value.length;
      final active =
          _focus.hasFocus &&
          (i == value.length ||
              (value.length == CodeInput.length && i == CodeInput.length - 1));
      return Expanded(
        child: Container(
          height: AppTokens.minTouchTarget,
          decoration: BoxDecoration(
            color: AppTokens.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: hasError
                  ? scheme.error
                  : active
                  ? scheme.primary
                  : colors.interactiveBorder,
              width: active ? 3 : 2,
            ),
          ),
          alignment: Alignment.center,
          child: FittedBox(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                filled ? value[i] : '',
                style: text.headlineMedium?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.label, style: text.titleMedium),
        const SizedBox(height: 8),
        Stack(
          children: [
            ExcludeSemantics(
              child: Row(
                children: [
                  for (var i = 0; i < CodeInput.length; i++) ...[
                    if (i > 0) SizedBox(width: i == 3 ? 16 : 8),
                    box(i),
                  ],
                ],
              ),
            ),
            Positioned.fill(
              child: Semantics(
                label: widget.label,
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  autofocus: widget.autofocus,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(CodeInput.length),
                  ],
                  showCursor: false,
                  style: const TextStyle(color: Colors.transparent),
                  decoration: const InputDecoration(
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    counterText: '',
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (hasError) ...[
          const SizedBox(height: 8),
          Text(
            widget.errorText!,
            style: text.bodyMedium?.copyWith(color: scheme.error),
          ),
        ],
      ],
    );
  }
}
