import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/page_bar.dart';
import '../../../../services/service_providers.dart';
import '../../../auth/providers/auth_providers.dart';
import '../widgets/picture_picker.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});
  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final u = ref.read(currentUserProvider).value;
    _name.text = u?.name ?? '';
    _phone.text = u?.phone ?? '';
    _email.text = u?.email ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final uid = ref.read(uidProvider);
    if (uid == null) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(userRepositoryProvider)
          .updateProfile(uid, name: _name.text, phone: _phone.text.replaceAll(' ', ''), email: _email.text);
      if (mounted) {
        showSnack(context, 'Details saved');
        context.pop();
      }
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final signInEmail = ref.watch(signInEmailProvider);
    return Scaffold(
      appBar: const PageBar('Edit Details'),
      body: Form(
        key: _form,
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: PageLayout.insets(context, top: Space.x16),
          children: [
            // Without a portrait it shows the initials, which follow the name as it is typed.
            Center(
              child: ValueListenableBuilder(
                valueListenable: _name,
                builder: (_, name, _) => PictureButton(name: name.text),
              ),
            ),
            const SizedBox(height: Space.x24),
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
              controller: _phone,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              decoration: const InputDecoration(
                labelText: 'Phone number',
                helperText: 'The rider calls this number',
                prefixIcon: Icon(LucideIcons.phone, size: 20),
              ),
              validator: Validators.optionalPhone,
            ),
            const SizedBox(height: Space.x12),
            TextFormField(
              controller: _email,
              enabled: signInEmail == null,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Email',
                helperText: signInEmail == null ? null : 'You log in with this email, so it cannot be changed here',
                prefixIcon: const Icon(LucideIcons.mail, size: 20),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? null : Validators.email(v),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomBar(
        line: false,
        child: PrimaryButton(label: 'Save Details', loading: _saving, onPressed: _save),
      ),
    );
  }
}
