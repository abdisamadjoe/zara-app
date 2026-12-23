import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/rows.dart';
import '../../../../core/widgets/tabs.dart';
import '../../../../models/address.dart';
import '../../../../services/service_providers.dart';
import '../../../auth/providers/auth_providers.dart';

/// Add or edit an address. Pops with the saved address id.
Future<String?> showAddressForm(BuildContext context, {Address? address}) => showModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _AddressForm(address: address),
);

class _AddressForm extends ConsumerStatefulWidget {
  const _AddressForm({this.address});
  final Address? address;
  @override
  ConsumerState<_AddressForm> createState() => _AddressFormState();
}

class _AddressFormState extends ConsumerState<_AddressForm> {
  final _form = GlobalKey<FormState>();
  late final _label = TextEditingController(text: widget.address?.label ?? 'Home');
  late final _details = TextEditingController(text: widget.address?.details ?? '');
  late final _landmark = TextEditingController(text: widget.address?.landmark ?? '');
  late bool _isDefault = widget.address?.isDefault ?? false;
  bool _saving = false;

  @override
  void dispose() {
    _label.dispose();
    _details.dispose();
    _landmark.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final uid = ref.read(uidProvider);
    if (uid == null) return;
    setState(() => _saving = true);
    try {
      final id = await ref
          .read(userRepositoryProvider)
          .saveAddress(
            uid,
            Address(
              id: widget.address?.id ?? '',
              label: _label.text.trim(),
              details: _details.text.trim(),
              landmark: _landmark.text.trim(),
              isDefault: _isDefault,
            ),
          );
      if (mounted) Navigator.pop(context, id);
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const labels = ['Home', 'Work', 'Other'];
    const gap = SizedBox(height: Space.x12);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(Space.x16, 0, Space.x16, MediaQuery.viewInsetsOf(context).bottom + Space.x24),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.address == null ? 'Add Address' : 'Edit Address', style: AppText.bar),
            const SizedBox(height: Space.x16),
            SegmentTabs<String>(
              items: [for (final l in labels) (l, l)],
              selected: labels.contains(_label.text) ? _label.text : 'Other',
              onSelected: (l) => setState(() => _label.text = l),
            ),
            gap,
            TextFormField(
              controller: _details,
              minLines: 1,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Address',
                prefixIcon: Icon(LucideIcons.mapPin, size: 20),
                helperText: 'District, street, house or building',
              ),
              validator: (v) => Validators.required(v, 'Address'),
            ),
            gap,
            TextFormField(
              controller: _landmark,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Landmark',
                prefixIcon: Icon(LucideIcons.signpost, size: 20),
                helperText: 'Optional, for example opposite the mosque',
              ),
            ),
            const SizedBox(height: Space.x8),
            SwitchRow(
              title: 'Use as default address',
              value: _isDefault,
              onChanged: (v) => setState(() => _isDefault = v),
            ),
            gap,
            PrimaryButton(label: 'Save Address', loading: _saving, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
