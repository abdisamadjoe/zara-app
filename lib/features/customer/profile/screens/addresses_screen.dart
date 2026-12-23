import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/cards.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/page_bar.dart';
import '../../../../models/address.dart';
import '../../../../services/service_providers.dart';
import '../../../auth/providers/auth_providers.dart';
import '../providers/profile_providers.dart';
import '../widgets/address_form_sheet.dart';

class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref, Address address) async {
    final ok = await confirm(
      context,
      title: 'Delete ${address.label}?',
      message: address.oneLine,
      confirmLabel: 'Delete',
      danger: true,
    );
    final uid = ref.read(uidProvider);
    if (!ok || uid == null || !context.mounted) return;
    await attempt(context, () => ref.read(userRepositoryProvider).deleteAddress(uid, address.id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: const PageBar('Addresses'),
      body: AsyncView<List<Address>>(
        value: ref.watch(addressesProvider),
        onRetry: () => ref.invalidate(addressesProvider),
        builder: (list) => list.isEmpty
            ? const EmptyState(
                icon: LucideIcons.mapPin,
                title: 'No addresses yet',
                message: 'Save one now and checkout fills it in for you.',
              )
            : ListView.separated(
                padding: PageLayout.insets(context),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: Space.x12),
                itemBuilder: (_, i) => _AddressCard(address: list[i], onDelete: () => _delete(context, ref, list[i])),
              ),
      ),
      bottomNavigationBar: BottomBar(
        line: false,
        child: PrimaryButton(label: 'Add Address', icon: LucideIcons.plus, onPressed: () => showAddressForm(context)),
      ),
    );
  }
}

/// Tap to change it. The one checkout fills in is green, like every chosen thing.
class _AddressCard extends StatelessWidget {
  const _AddressCard({required this.address, required this.onDelete});
  final Address address;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => OutlineCard(
    padding: const EdgeInsets.fromLTRB(Space.x16, Space.x4, Space.x4, Space.x16),
    color: address.isDefault ? AppColors.green50 : AppColors.page,
    onTap: () => showAddressForm(context, address: address),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: Space.x12),
          child: Icon(
            switch (address.label.toLowerCase()) {
              'home' => LucideIcons.house,
              'work' => LucideIcons.briefcase,
              _ => LucideIcons.mapPin,
            },
            size: 22,
            color: address.isDefault ? AppColors.accent : AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: Space.x12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: Space.x12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: Space.x8,
                  runSpacing: Space.x4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(address.label, style: AppText.section),
                    if (address.isDefault) const Pill('Default'),
                  ],
                ),
                const SizedBox(height: Space.x4),
                Text(address.oneLine, style: AppText.support),
              ],
            ),
          ),
        ),
        IconButton(
          tooltip: 'Delete ${address.label}',
          icon: const Icon(LucideIcons.trash2, size: 20, color: AppColors.textSecondary),
          onPressed: onDelete,
        ),
      ],
    ),
  );
}
