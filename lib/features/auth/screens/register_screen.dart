import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/password_field.dart';
import '../../../services/auth_service.dart';
import '../../../services/service_providers.dart';
import '../providers/auth_providers.dart';
import 'auth_scaffold.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController(text: '+252');
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    final registering = ref.read(registeringProvider.notifier)..set(true);
    try {
      await ref
          .read(authServiceProvider)
          .registerWithEmail(
            name: _name.text,
            phone: _phone.text.replaceAll(' ', ''),
            email: _email.text,
            password: _password.text,
          );
    } catch (e) {
      if (mounted) showSnack(context, authErrorMessage(e), error: true);
    } finally {
      registering.set(false);
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: Space.x12);
    return AuthScaffold(
      title: 'Create Your',
      accent: 'Account',
      footer: AuthSwitch(
        question: 'Already have an account?',
        action: 'Log In',
        onTap: _loading ? null : () => context.canPop() ? context.pop() : context.go('/login'),
      ),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.name],
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Full name',
                prefixIcon: Icon(LucideIcons.userRound, size: 20),
              ),
              validator: (v) => Validators.required(v, 'Name'),
            ),
            gap,
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Phone number',
                helperText: 'The rider calls this number',
                prefixIcon: Icon(LucideIcons.phone, size: 20),
              ),
              validator: Validators.phone,
            ),
            gap,
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(LucideIcons.mail, size: 20)),
              validator: Validators.email,
            ),
            gap,
            PasswordField(controller: _password, isNew: true, onSubmitted: _submit),
            const SizedBox(height: Space.x24),
            PrimaryButton(label: 'Create Account', loading: _loading, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
