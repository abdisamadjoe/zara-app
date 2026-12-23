import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/providers/catalog_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/docket.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/rows.dart';
import '../../../../core/widgets/page_bar.dart';
import '../../../../models/address.dart';
import '../../../../models/order.dart';
import '../../../../services/service_providers.dart';
import '../../../auth/providers/auth_providers.dart';
import '../../cart/providers/cart_providers.dart';
import '../../cart/widgets/totals.dart';
import '../../profile/providers/profile_providers.dart';
import '../../profile/widgets/address_form_sheet.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});
  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _note = TextEditingController();
  String? _addressId;
  bool _placing = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider).value;
    _name.text = user?.name ?? '';
    _phone.text = user?.phone ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _note.dispose();
    super.dispose();
  }

  Address? _selected(List<Address> list) {
    if (list.isEmpty) return null;
    return list.where((a) => a.id == _addressId).firstOrNull ??
        list.where((a) => a.isDefault).firstOrNull ??
        list.first;
  }

  Future<void> _place(Address? address) async {
    if (!_form.currentState!.validate()) return;
    if (address == null) {
      showSnack(context, 'Add a delivery address first', error: true);
      return;
    }
    final settings = ref.read(settingsProvider).value;
    if (settings == null || !settings.exists || !settings.isOpen) {
      showSnack(context, 'Zara is closed right now, so this order was not placed', error: true);
      return;
    }
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;
    final pricing = ref.read(cartPricingProvider);
    if (pricing.hasUnavailable || pricing.availableLines.isEmpty) {
      showSnack(context, 'Your cart has changed. Go back and check it.', error: true);
      return;
    }

    setState(() => _placing = true);
    try {
      final id = await ref
          .read(orderRepositoryProvider)
          .placeOrder(
            userId: user.uid,
            customerName: _name.text,
            customerPhone: _phone.text.replaceAll(' ', ''),
            address: address,
            items: [
              for (final l in pricing.availableLines)
                OrderItem(
                  foodId: l.item.foodId,
                  name: l.food!.name,
                  price: l.unitPrice,
                  qty: l.item.qty,
                  size: l.item.size,
                  extras: l.item.extras,
                  imageUrl: l.food!.imageUrl,
                ),
            ],
            subtotal: pricing.totals.subtotal,
            discount: pricing.totals.discount,
            deliveryFee: pricing.totals.deliveryFee,
            serviceFee: pricing.totals.serviceFee,
            promoCode: pricing.promoCode,
            paymentMethod: AppConstants.paymentCash,
            note: _note.text,
          );
      ref.read(cartProvider.notifier).clear();
      if (mounted) context.go('/order-success/$id');
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _placing = false);
    }
  }

  Future<void> _addAddress() async {
    final id = await showAddressForm(context);
    if (id != null && mounted) setState(() => _addressId = id);
  }

  @override
  Widget build(BuildContext context) {
    final pricing = ref.watch(cartPricingProvider);
    final addresses = ref.watch(addressesProvider);
    final settings = ref.watch(settingsProvider).value;
    final selected = _selected(addresses.value ?? const []);
    final closed = settings != null && (!settings.exists || !settings.isOpen);
    const gap = SizedBox(height: Space.x24);

    return Scaffold(
      appBar: const PageBar('Checkout'),
      body: Form(
        key: _form,
        child: ListView(
          padding: PageLayout.insets(context, bottom: Space.x24),
          children: [
            if (closed)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.x8),
                child: Notice(
                  settings.openingHours.isEmpty
                      ? 'Zara is closed right now, so orders cannot be placed.'
                      : 'Zara is closed right now, so orders cannot be placed. Opening hours: ${settings.openingHours}',
                ),
              ),
            const SectionTitle('Deliver to'),
            addresses.when(
              loading: () => const SkeletonBox(height: 56, radius: Corner.control),
              error: (e, _) => Text(friendlyError(e), style: AppText.support),
              data: (list) => RadioGroup<String>(
                groupValue: selected?.id,
                onChanged: (v) => setState(() => _addressId = v),
                child: Column(
                  children: [
                    for (final a in list) ...[
                      MergeSemantics(
                        child: ActionRow(
                          title: a.label,
                          subtitle: a.oneLine,
                          onTap: () => setState(() => _addressId = a.id),
                          trailing: Radio<String>(value: a.id),
                        ),
                      ),
                      const Divider(),
                    ],
                    ActionRow(icon: LucideIcons.plus, title: 'Add an address', onTap: _addAddress),
                  ],
                ),
              ),
            ),
            gap,
            const SectionTitle('Contact'),
            const SizedBox(height: Space.x4),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.name],
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (v) => Validators.required(v, 'Name'),
            ),
            const SizedBox(height: Space.x12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              decoration: const InputDecoration(labelText: 'Phone number', helperText: 'The rider calls this number'),
              validator: Validators.phone,
            ),
            gap,
            const SectionTitle('Payment'),
            const ActionRow(
              icon: LucideIcons.banknote,
              title: 'Cash on delivery',
              subtitle: 'Pay the rider when your food arrives',
              trailing: Icon(LucideIcons.check, size: 20, color: AppColors.accent),
            ),
            gap,
            const SectionTitle('Note for the kitchen'),
            const SizedBox(height: Space.x4),
            TextField(
              controller: _note,
              minLines: 1,
              maxLines: 4,
              maxLength: 200,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'Optional, for example no onions'),
            ),
            const SizedBox(height: Space.x16),
            const SectionTitle('Your order'),
            const SizedBox(height: Space.x4),
            Docket(
              groups: [
                [
                  for (final l in pricing.availableLines)
                    DocketRow(
                      l.item.name,
                      Money.format(l.unitPrice * l.item.qty),
                      lead: '${l.item.qty}',
                      note: l.item.choices,
                    ),
                ],
                ...totalsGroups(pricing.totals),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomBar(
        child: PrimaryButton(
          label: 'Place order',
          figure: Money.format(pricing.totals.total),
          loading: _placing,
          onPressed: closed || pricing.availableLines.isEmpty ? null : () => _place(selected),
        ),
      ),
    );
  }
}
