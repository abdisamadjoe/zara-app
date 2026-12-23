import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/providers/catalog_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/phone.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/cards.dart';
import '../../../../core/widgets/rows.dart';
import '../../../../core/widgets/page_bar.dart';

/// Every answer describes something the app does. Delivery times and refunds are Zara's to add.
class HelpScreen extends ConsumerWidget {
  const HelpScreen({super.key});

  static const _questions = [
    ('How do I pay?', 'In cash, to the rider, when your order arrives.'),
    (
      'Can I cancel an order?',
      'Yes, until the kitchen starts on it. Open the order and tap Cancel Order. After that, call the restaurant.',
    ),
    (
      'How do I know where my order is?',
      'Open Orders. Each step shows the time it happened, and you get a notification when it changes.',
    ),
    ('Something is wrong with my order', 'Call the restaurant and give your order number.'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).value;
    final phone = settings?.phone ?? '';
    final hours = settings?.openingHours ?? '';
    return Scaffold(
      appBar: const PageBar('Help'),
      body: ListView(
        padding: PageLayout.insets(context),
        children: [
          if (phone.isNotEmpty || hours.isNotEmpty) ...[
            OutlineCard(
              color: AppColors.green50,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Talk to the restaurant', style: AppText.bar),
                  const SizedBox(height: Space.x4),
                  if (hours.isNotEmpty) Text(hours, style: AppText.support),
                  if (phone.isNotEmpty) ...[
                    const SizedBox(height: Space.x16),
                    PrimaryButton(
                      label: 'Call $phone',
                      icon: LucideIcons.phone,
                      onPressed: () => callPhone(context, phone),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: Space.x24),
          ],
          const SectionTitle('Questions'),
          const SizedBox(height: Space.x8),
          RowCard(
            rows: [
              for (final (question, answer) in _questions)
                Padding(
                  padding: const EdgeInsets.all(Space.x16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(question, style: AppText.name),
                      const SizedBox(height: Space.x4),
                      Text(answer, style: AppText.support),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
