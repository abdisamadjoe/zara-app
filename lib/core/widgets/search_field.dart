import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_colors.dart';

/// Search pill with a clear button. [onChanged] gets the trimmed, lower-cased text.
class SearchField extends StatefulWidget {
  const SearchField({super.key, required this.hint, required this.onChanged, this.focusNode, this.trailing});
  final String hint;
  final ValueChanged<String> onChanged;
  final FocusNode? focusNode;

  /// Shown at the end while there is nothing to clear.
  final Widget? trailing;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _changed(String text) {
    setState(() {});
    widget.onChanged(text.trim().toLowerCase());
  }

  OutlineInputBorder _pill(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: const BorderRadius.all(Radius.circular(26)),
    borderSide: BorderSide(color: color, width: width),
  );

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      focusNode: widget.focusNode,
      textInputAction: TextInputAction.search,
      onChanged: _changed,
      textAlignVertical: TextAlignVertical.center,
      decoration: InputDecoration(
        hintText: widget.hint,
        isDense: true,
        fillColor: AppColors.page,
        constraints: const BoxConstraints(minHeight: 52),
        enabledBorder: _pill(AppColors.sunken),
        focusedBorder: _pill(AppColors.accent, 1.5),
        prefixIcon: const Padding(
          padding: EdgeInsets.only(left: 4),
          child: Icon(LucideIcons.search, size: 22, color: AppColors.text),
        ),
        suffixIcon: _controller.text.isEmpty
            ? widget.trailing
            : IconButton(
                tooltip: 'Clear search',
                icon: const Icon(LucideIcons.x, size: 20),
                onPressed: () {
                  _controller.clear();
                  _changed('');
                },
              ),
      ),
    );
  }
}
