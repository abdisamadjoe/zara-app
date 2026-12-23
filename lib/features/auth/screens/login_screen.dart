import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/password_field.dart';
import '../../../core/widgets/rows.dart';
import '../../../services/auth_service.dart';
import '../../../services/service_providers.dart';
import 'auth_scaffold.dart';
import 'otp_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController(text: '+252');
  bool _usePhone = false;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    final auth = ref.read(authServiceProvider);
    try {
      if (_usePhone) {
        final phone = _phone.text.replaceAll(' ', '');
        final sent = await auth.startPhoneVerification(phone);
        if (sent != null && mounted) {
          context.push(
            '/otp',
            extra: OtpArgs(phone: phone, verificationId: sent.verificationId, resendToken: sent.resendToken),
          );
        }
      } else {
        await auth.signInWithEmail(_email.text, _password.text);
      }
    } catch (e) {
      if (mounted) showSnack(context, authErrorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _forgotPassword() async {
    final email = await promptText(
      context,
      title: 'Reset your password',
      message: 'You get an email with a link to set a new one.',
      fieldLabel: 'Email',
      confirmLabel: 'Send link',
      initial: _email.text,
      keyboardType: TextInputType.emailAddress,
      validator: Validators.email,
    );
    if (email == null || !mounted) return;
    try {
      await ref.read(authServiceProvider).sendPasswordReset(email);
      if (mounted) showSnack(context, 'Link sent to $email');
    } catch (e) {
      if (mounted) showSnack(context, authErrorMessage(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Log In to',
      accent: 'Order',
      footer: AuthSwitch(
        question: 'New to Zara?',
        action: 'Create Account',
        onTap: _loading ? null : () => context.push('/register'),
      ),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_usePhone)
              TextFormField(
                key: const ValueKey('phone'),
                controller: _phone,
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumber],
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  helperText: 'You get a 6-digit code by SMS. No password needed.',
                  prefixIcon: Icon(LucideIcons.phone, size: 20),
                ),
                validator: Validators.phone,
                onFieldSubmitted: (_) => _submit(),
              )
            else ...[
              TextFormField(
                key: const ValueKey('email'),
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(LucideIcons.mail, size: 20)),
                validator: Validators.email,
              ),
              const SizedBox(height: Space.x12),
              PasswordField(controller: _password, onSubmitted: _submit),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(style: flushRight, onPressed: _forgotPassword, child: const Text('Forgot Password?')),
              ),
            ],
            SizedBox(height: _usePhone ? Space.x24 : Space.x4),
            PrimaryButton(label: _usePhone ? 'Send Code' : 'Log In', loading: _loading, onPressed: _submit),
            const OrDivider(),
            SecondaryButton(
              label: _usePhone ? 'Use Email' : 'Use Phone Number',
              icon: _usePhone ? LucideIcons.mail : LucideIcons.smartphone,
              onPressed: _loading ? null : () => setState(() => _usePhone = !_usePhone),
            ),
          ],
        ),
      ),
    );
  }
}
