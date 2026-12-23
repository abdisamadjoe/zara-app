import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_tokens.dart';

/// Six boxes for the SMS code. Underneath is one ordinary field, so pasting, deleting, the phone's
/// "fill in code" suggestion and screen readers all work as usual.
class CodeField extends StatefulWidget {
  const CodeField({super.key, required this.controller, required this.onDone});
  final TextEditingController controller;

  /// All six digits are in.
  final VoidCallback onDone;

  static const length = 6;

  @override
  State<CodeField> createState() => _CodeFieldState();
}

class _CodeFieldState extends State<CodeField> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      ExcludeSemantics(
        child: ListenableBuilder(
          listenable: Listenable.merge([widget.controller, _focus]),
          builder: (context, _) {
            final code = widget.controller.text;
            return Row(
              children: [
                for (var i = 0; i < CodeField.length; i++) ...[
                  if (i > 0) const SizedBox(width: Space.x8),
                  Expanded(
                    child: _Box(
                      digit: i < code.length ? code[i] : '',
                      active: _focus.hasFocus && i == code.length.clamp(0, CodeField.length - 1),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
      Positioned.fill(
        child: Semantics(
          label: '6-digit code',
          child: TextField(
            controller: widget.controller,
            focusNode: _focus,
            autofocus: true,
            showCursor: false,
            enableInteractiveSelection: false,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(CodeField.length),
            ],
            // The boxes show the digits.
            style: const TextStyle(color: Colors.transparent, fontSize: 1),
            expands: true,
            maxLines: null,
            decoration: const InputDecoration(
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            onChanged: (v) {
              if (v.length == CodeField.length) widget.onDone();
            },
          ),
        ),
      ),
    ],
  );
}

class _Box extends StatelessWidget {
  const _Box({required this.digit, required this.active});
  final String digit;
  final bool active;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: Motion.of(context),
    height: 60,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: digit.isEmpty ? AppColors.page : AppColors.chosen,
      borderRadius: Corner.tile,
      border: Border.all(
        color: active ? AppColors.accent : (digit.isEmpty ? AppColors.fieldLine : AppColors.chosen),
        width: active ? 1.5 : 1,
      ),
    ),
    // Six across leaves no room to grow with the text size; the digits are already large.
    child: Text(digit, textScaler: TextScaler.noScaling, style: AppText.title),
  );
}
