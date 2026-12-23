import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/net_image.dart';
import '../../../services/service_providers.dart';

/// Tap to pick a photo; it is uploaded straight away and [onChanged] gets the URL.
class ImagePickerField extends ConsumerStatefulWidget {
  const ImagePickerField({
    super.key,
    required this.url,
    required this.folder,
    required this.onChanged,
    this.height = 192,
  });
  final String url;
  final String folder;
  final ValueChanged<String> onChanged;
  final double height;

  @override
  ConsumerState<ImagePickerField> createState() => _ImagePickerFieldState();
}

class _ImagePickerFieldState extends ConsumerState<ImagePickerField> {
  bool _uploading = false;

  Future<void> _pick() async {
    final storage = ref.read(storageServiceProvider);
    final file = await storage.pickImage();
    if (file == null || !mounted) return;
    setState(() => _uploading = true);
    await attempt(context, () async => widget.onChanged(await storage.uploadImage(widget.folder, file)));
    if (mounted) setState(() => _uploading = false);
  }

  @override
  Widget build(BuildContext context) {
    final empty = widget.url.isEmpty;
    return Semantics(
      button: true,
      label: _uploading ? 'Uploading photo' : (empty ? 'Add a photo' : 'Change the photo'),
      excludeSemantics: true,
      onTap: _uploading ? null : _pick,
      child: Material(
        color: AppColors.raised,
        borderRadius: Corner.photo,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _uploading ? null : _pick,
          child: SizedBox(
            height: widget.height,
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (!empty) Positioned.fill(child: NetImage(widget.url)),
                if (_uploading)
                  const Positioned.fill(
                    child: ColoredBox(
                      color: Color(0xCCFFFFFF),
                      child: Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator())),
                    ),
                  )
                else if (empty)
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(LucideIcons.imagePlus, size: 24, color: AppColors.textSecondary),
                      const SizedBox(height: Space.x8),
                      Text('Add a photo', style: AppText.label.copyWith(color: AppColors.textSecondary)),
                    ],
                  )
                else
                  Positioned(
                    right: Space.x12,
                    bottom: Space.x12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: Space.x12, vertical: Space.x8),
                      decoration: const BoxDecoration(color: AppColors.page, borderRadius: Corner.control),
                      child: const Text('Change photo', style: AppText.label),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
