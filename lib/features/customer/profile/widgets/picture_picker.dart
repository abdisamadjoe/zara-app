import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/user_photo.dart';
import '../../../auth/providers/auth_providers.dart';
import '../providers/profile_providers.dart';

/// The customer's own picture, large, with a small camera. Tapping it opens the thirty portraits.
class PictureButton extends ConsumerWidget {
  const PictureButton({super.key, this.name, this.size = 96, this.color = AppColors.chosen});

  /// The name while it is being typed. The saved one when left out.
  final String? name;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    return Tooltip(
      message: 'Change Picture',
      child: Semantics(
        button: true,
        child: InkResponse(
          radius: size * 0.6,
          onTap: () => showPicturePicker(context),
          child: Stack(
            children: [
              UserPhoto(name: name ?? user?.name ?? '', avatar: user?.avatar ?? '', size: size, color: color),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.page, width: 2),
                  ),
                  child: const Icon(LucideIcons.camera, size: 16, color: AppColors.onAccent),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showPicturePicker(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  useRootNavigator: true,
  builder: (_) => const _PicturePicker(),
);

/// Tapping a face saves it and closes.
class _PicturePicker extends ConsumerWidget {
  const _PicturePicker();

  Future<void> _choose(BuildContext context, WidgetRef ref, String id) async {
    final save = ref.read(setAvatarProvider);
    await attempt(context, () async {
      await save(id);
      if (context.mounted) Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    final chosen = user?.avatar ?? '';
    return LayoutBuilder(
      builder: (context, box) => CustomScrollView(
        shrinkWrap: true,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(Space.x16, 0, Space.x16, Space.x16),
            sliver: SliverToBoxAdapter(
              child: Semantics(header: true, child: const Text('Choose Your Picture', style: AppText.bar)),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Space.x16),
            sliver: SliverGrid.count(
              crossAxisCount: box.maxWidth < 560 ? 5 : 6,
              mainAxisSpacing: Space.x12,
              crossAxisSpacing: Space.x12,
              children: [
                for (final p in Portrait.all)
                  _Choice(portrait: p, chosen: p.id == chosen, onTap: () => _choose(context, ref, p.id)),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(Space.x16),
            sliver: SliverToBoxAdapter(
              child: chosen.isEmpty
                  ? const SizedBox.shrink()
                  : SecondaryButton(label: 'Use My Initials', onPressed: () => _choose(context, ref, '')),
            ),
          ),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.portrait, required this.chosen, required this.onTap});
  final Portrait portrait;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: chosen,
    label: portrait.label,
    child: InkResponse(
      onTap: onTap,
      child: LayoutBuilder(
        builder: (_, box) => Stack(
          children: [
            Container(
              padding: EdgeInsets.all(chosen ? 4 : 0),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: chosen ? Border.all(color: AppColors.accent, width: 3) : null,
              ),
              child: UserPhoto(
                name: '',
                avatar: portrait.id,
                size: box.maxWidth - (chosen ? 14 : 0),
                color: AppColors.photoWaiting,
              ),
            ),
            if (chosen)
              const Positioned(
                right: 0,
                bottom: 0,
                child: CircleAvatar(
                  radius: 10,
                  backgroundColor: AppColors.accent,
                  child: Icon(LucideIcons.check, size: 14, color: AppColors.onAccent),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
