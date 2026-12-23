import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/catalog_providers.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/rows.dart';
import '../../../../core/widgets/page_bar.dart';
import '../../../../models/restaurant_settings.dart';
import '../../../../services/service_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final loaded = settings.value;
    if (loaded != null) return _SettingsForm(initial: loaded);
    return Scaffold(
      appBar: const PageBar('Restaurant settings'),
      body: AsyncView<RestaurantSettings>(
        value: settings,
        onRetry: () => ref.invalidate(settingsProvider),
        builder: (_) => const SizedBox.shrink(),
      ),
    );
  }
}

class _SettingsForm extends ConsumerStatefulWidget {
  const _SettingsForm({required this.initial});
  final RestaurantSettings initial;
  @override
  ConsumerState<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends ConsumerState<_SettingsForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial.name);
  late final _phone = TextEditingController(text: widget.initial.phone);
  late final _hours = TextEditingController(text: widget.initial.openingHours);
  late final _fee = TextEditingController(text: Money.toInput(widget.initial.deliveryFee));
  late final _min = TextEditingController(text: Money.toInput(widget.initial.minOrder));
  late final _freeFrom = TextEditingController(text: Money.toInput(widget.initial.freeDeliveryFrom));
  late final _service = TextEditingController(text: Money.toInput(widget.initial.serviceFee));
  late final _time = TextEditingController(text: widget.initial.deliveryTime);
  late final _currency = TextEditingController(text: widget.initial.currency);
  late bool _open = widget.initial.isOpen;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _hours, _fee, _min, _freeFrom, _service, _time, _currency]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(settingsRepositoryProvider)
          .save(
            RestaurantSettings(
              name: _name.text.trim(),
              phone: _phone.text.replaceAll(' ', ''),
              openingHours: _hours.text.trim(),
              isOpen: _open,
              deliveryFee: Money.parse(_fee.text) ?? 0,
              minOrder: Money.parse(_min.text) ?? 0,
              freeDeliveryFrom: Money.parse(_freeFrom.text) ?? 0,
              serviceFee: Money.parse(_service.text) ?? 0,
              deliveryTime: _time.text.trim(),
              currency: _currency.text.trim().toUpperCase(),
            ),
          );
      if (mounted) showSnack(context, 'Settings saved');
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: Space.x12);
    const amount = TextInputType.numberWithOptions(decimal: true);
    return Scaffold(
      appBar: const PageBar('Restaurant settings'),
      body: Form(
        key: _form,
        child: ListView(
          padding: PageLayout.insets(context, bottom: Space.x24),
          children: [
            if (!widget.initial.exists) const Notice('Save these settings once before customers can order.'),
            SwitchRow(
              title: 'Open for orders',
              subtitle: 'When off, customers can look at the menu but not order',
              value: _open,
              onChanged: (v) => setState(() => _open = v),
            ),
            gap,
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Restaurant name'),
              validator: (v) => Validators.required(v, 'Name'),
            ),
            gap,
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone number',
                helperText: 'Customers call this from the Help page',
              ),
              validator: Validators.optionalPhone,
            ),
            gap,
            TextFormField(
              controller: _hours,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Opening hours',
                helperText: 'For example every day, 10:00 to 23:00',
              ),
            ),
            const SizedBox(height: Space.x24),
            const SectionTitle('Delivery'),
            const SizedBox(height: Space.x4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _fee,
                    keyboardType: amount,
                    decoration: const InputDecoration(labelText: 'Delivery fee', helperText: '0 for free delivery'),
                    validator: Validators.money,
                  ),
                ),
                const SizedBox(width: Space.x12),
                Expanded(
                  child: TextFormField(
                    controller: _min,
                    keyboardType: amount,
                    decoration: const InputDecoration(labelText: 'Minimum order', helperText: '0 for no minimum'),
                    validator: Validators.money,
                  ),
                ),
              ],
            ),
            gap,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _freeFrom,
                    keyboardType: amount,
                    decoration: const InputDecoration(
                      labelText: 'Free delivery from',
                      helperText: 'Food total. 0 for never',
                    ),
                    validator: Validators.money,
                  ),
                ),
                const SizedBox(width: Space.x12),
                Expanded(
                  child: TextFormField(
                    controller: _service,
                    keyboardType: amount,
                    decoration: const InputDecoration(labelText: 'Service fee', helperText: '0 for none'),
                    validator: Validators.money,
                  ),
                ),
              ],
            ),
            gap,
            TextFormField(
              controller: _time,
              decoration: const InputDecoration(
                labelText: 'Delivery time',
                helperText: 'Shown on every dish, for example 30-45 min. Empty hides it',
              ),
            ),
            gap,
            TextFormField(
              controller: _currency,
              textCapitalization: TextCapitalization.characters,
              maxLength: 3,
              decoration: const InputDecoration(
                labelText: 'Currency',
                helperText: '3-letter code, for example USD',
                counterText: '',
              ),
              validator: (v) =>
                  RegExp(r'^[A-Za-z]{3}$').hasMatch(v?.trim() ?? '') ? null : 'Use a 3-letter code, for example USD',
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomBar(
        child: PrimaryButton(label: 'Save settings', loading: _saving, onPressed: _save),
      ),
    );
  }
}
