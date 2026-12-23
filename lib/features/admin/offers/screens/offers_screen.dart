import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/providers/catalog_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/dates.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/page_bar.dart';
import '../../../../models/offer.dart';

class OffersScreen extends ConsumerWidget {
  const OffersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    return Scaffold(
      appBar: const PageBar('Offers'),
      bottomNavigationBar: BottomBar(
        child: PrimaryButton(label: 'Add offer', onPressed: () => context.push('/admin/offers/new')),
      ),
      body: AsyncView<List<Offer>>(
        value: ref.watch(offersProvider),
        onRetry: () => ref.invalidate(offersProvider),
        builder: (list) => list.isEmpty
            ? const EmptyState(
                icon: LucideIcons.tag,
                title: 'No offers yet',
                message:
                    'An offer takes a percentage off some dishes or a whole category between two dates, '
                    'and shows on the home page while it runs.',
              )
            : ListView.separated(
                padding: PageLayout.insets(context, top: 0),
                itemCount: list.length,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (_, i) => _OfferRow(offer: list[i], now: now),
              ),
      ),
    );
  }
}

class _OfferRow extends StatelessWidget {
  const _OfferRow({required this.offer, required this.now});
  final Offer offer;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final (state, color) = offer.isLive(now)
        ? ('Running', AppColors.accent)
        : now.isAfter(offer.endsAt)
        ? ('Ended', AppColors.textMuted)
        : !offer.isActive
        ? ('Paused', AppColors.textMuted)
        : ('Scheduled', AppColors.warning);
    return InkWell(
      onTap: () => context.push('/admin/offers/${offer.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.x16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(offer.title, style: AppText.item),
                  Text(
                    '${offer.discountPercent}% off${offer.code.isEmpty ? '' : ' with the code ${offer.code}'}',
                    style: AppText.support,
                  ),
                  Text('${Dates.day(offer.startsAt)} to ${Dates.day(offer.endsAt)}', style: AppText.support),
                ],
              ),
            ),
            const SizedBox(width: Space.x12),
            Text(state, style: AppText.label.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}
