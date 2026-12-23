import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../utils/validators.dart';

class PasswordField extends StatefulWidget {
  const PasswordField({super.key, required this.controller, this.isNew = false, this.onSubmitted});
  final TextEditingController controller;

  /// Choosing a password, rather than typing an existing one.
  final bool isNew;
  final VoidCallback? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    obscureText: _hidden,
    autofillHints: [widget.isNew ? AutofillHints.newPassword : AutofillHints.password],
    textInputAction: TextInputAction.done,
    decoration: InputDecoration(
      labelText: 'Password',
      prefixIcon: const Icon(LucideIcons.lock, size: 20),
      helperText: widget.isNew ? 'At least 6 characters' : null,
      suffixIcon: IconButton(
        tooltip: _hidden ? 'Show password' : 'Hide password',
        icon: Icon(_hidden ? LucideIcons.eye : LucideIcons.eyeOff, size: 20),
        onPressed: () => setState(() => _hidden = !_hidden),
      ),
    ),
    validator: Validators.password,
    onFieldSubmitted: (_) => widget.onSubmitted?.call(),
  );
}
