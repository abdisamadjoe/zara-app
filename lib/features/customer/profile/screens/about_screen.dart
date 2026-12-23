import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/providers/catalog_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/cards.dart';
import '../../../../core/widgets/rows.dart';
import '../../../../core/widgets/zara_logo.dart';
import '../../../../core/widgets/page_bar.dart';

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).value;
    return Scaffold(
      appBar: const PageBar('About'),
      body: ListView(
        padding: PageLayout.insets(context),
        children: [
          OutlineCard(
            color: AppColors.green50,
            padding: const EdgeInsets.symmetric(horizontal: Space.x16, vertical: Space.x32),
            child: Column(
              children: [
                const ZaraMark(size: 56),
                const SizedBox(height: Space.x16),
                Text(settings?.name ?? AppConstants.appName, textAlign: TextAlign.center, style: AppText.title),
                const Text('Version ${AppConstants.version}', style: AppText.support),
              ],
            ),
          ),
          const SizedBox(height: Space.x16),
          RowCard(
            rows: [
              ActionRow(
                padding: RowCard.inset,
                icon: LucideIcons.fileText,
                title: 'Open source licences',
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: AppConstants.appName,
                  applicationVersion: AppConstants.version,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
