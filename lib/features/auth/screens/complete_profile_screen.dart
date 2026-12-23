import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/feedback.dart';
import '../../../services/service_providers.dart';
import '../providers/auth_providers.dart';
import 'auth_scaffold.dart';

/// Shown once, after the first phone sign-in, to collect the customer's name.
class CompleteProfileScreen extends ConsumerStatefulWidget {
  const CompleteProfileScreen({super.key});
  @override
  ConsumerState<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends ConsumerState<CompleteProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final u = ref.read(authStateProvider).value;
    _name.text = u?.displayName ?? '';
    _email.text = u?.email ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ref.read(authServiceProvider).completeProfile(name: _name.text, email: _email.text);
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'What Is Your',
      accent: 'Name?',
      subtitle: 'The restaurant and the rider see this on your orders.',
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
            const SizedBox(height: Space.x12),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(
                labelText: 'Email',
                helperText: 'Optional',
                prefixIcon: Icon(LucideIcons.mail, size: 20),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? null : Validators.email(v),
            ),
            const SizedBox(height: Space.x24),
            PrimaryButton(label: 'Save and Continue', loading: _loading, onPressed: _save),
            const SizedBox(height: Space.x8),
            SecondaryButton(label: 'Use Another Account', onPressed: _loading ? null : () => signOut(ref)),
          ],
        ),
      ),
    );
  }
}
