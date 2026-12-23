import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/providers/catalog_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/net_image.dart';
import '../../../../core/widgets/rows.dart';
import '../../../../core/widgets/page_bar.dart';
import '../../../../models/category.dart';
import '../../../../services/service_providers.dart';
import '../../widgets/image_picker_field.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});
  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  /// Local order while a drag is being saved, so the list does not jump back.
  List<FoodCategory>? _optimistic;

  Future<void> _reorder(List<FoodCategory> list, int oldIndex, int newIndex) async {
    final items = [...list];
    items.insert(newIndex, items.removeAt(oldIndex));
    setState(() => _optimistic = items);
    try {
      await ref.read(menuRepositoryProvider).reorderCategories(items);
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _optimistic = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final side = PageLayout.margin(context);
    return Scaffold(
      appBar: const PageBar('Categories'),
      bottomNavigationBar: BottomBar(
        child: PrimaryButton(label: 'Add category', onPressed: () => _showForm(context)),
      ),
      body: AsyncView<List<FoodCategory>>(
        value: ref.watch(categoriesProvider),
        onRetry: () => ref.invalidate(categoriesProvider),
        loading: const SkeletonRows(photo: true),
        builder: (fromServer) {
          final list = _optimistic ?? fromServer;
          if (list.isEmpty) {
            return const EmptyState(
              icon: LucideIcons.layoutList,
              title: 'No categories yet',
              message: 'Categories group your dishes, for example Breakfast, Rice or Drinks.',
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(side, 0, side, Space.x8),
                child: const Text('Drag the handle to change the order customers see', style: AppText.support),
              ),
              Expanded(
                child: ReorderableListView.builder(
                  padding: EdgeInsets.only(bottom: Space.x24, left: side, right: side),
                  buildDefaultDragHandles: false,
                  itemCount: list.length,
                  onReorderItem: (a, b) => _reorder(list, a, b),
                  proxyDecorator: (child, _, _) =>
                      Material(color: AppColors.raised, borderRadius: Corner.control, child: child),
                  itemBuilder: (_, i) {
                    final c = list[i];
                    return InkWell(
                      key: ValueKey(c.id),
                      onTap: () => _showForm(context, category: c),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: Space.x8),
                        child: Row(
                          children: [
                            SizedBox(width: 64, height: 48, child: NetImage(c.imageUrl, radius: Corner.control)),
                            const SizedBox(width: Space.x12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(c.name, style: AppText.body),
                                  if (!c.isActive) const Text('Hidden from customers', style: AppText.support),
                                ],
                              ),
                            ),
                            ReorderableDragStartListener(
                              index: i,
                              child: const SizedBox(
                                width: Space.x48,
                                height: Space.x48,
                                child: Icon(
                                  LucideIcons.gripVertical,
                                  color: AppColors.textMuted,
                                  semanticLabel: 'Drag to reorder',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showForm(BuildContext context, {FoodCategory? category}) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _CategoryForm(category: category),
  );
}

class _CategoryForm extends ConsumerStatefulWidget {
  const _CategoryForm({this.category});
  final FoodCategory? category;
  @override
  ConsumerState<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends ConsumerState<_CategoryForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.category?.name ?? '');
  late String _imageUrl = widget.category?.imageUrl ?? '';
  late bool _active = widget.category?.isActive ?? true;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(menuRepositoryProvider)
          .saveCategory(
            FoodCategory(
              id: widget.category?.id ?? '',
              name: _name.text.trim(),
              imageUrl: _imageUrl,
              sortOrder: widget.category?.sortOrder ?? 0,
              isActive: _active,
            ),
          );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final ok = await confirm(
      context,
      title: 'Delete ${widget.category!.name}?',
      message: 'You can only delete a category that has no dishes.',
      confirmLabel: 'Delete',
      danger: true,
    );
    if (!ok) return;
    try {
      await ref.read(menuRepositoryProvider).deleteCategory(widget.category!.id);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.category == null;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(Space.x16, 0, Space.x16, MediaQuery.viewInsetsOf(context).bottom + Space.x24),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(isNew ? 'Add category' : 'Edit category', style: AppText.bar)),
                if (!isNew)
                  IconButton(
                    tooltip: 'Delete category',
                    icon: const Icon(LucideIcons.trash2),
                    onPressed: _saving ? null : _delete,
                  ),
              ],
            ),
            const SizedBox(height: Space.x12),
            ImagePickerField(
              url: _imageUrl,
              folder: 'category_images',
              height: 144,
              onChanged: (u) => setState(() => _imageUrl = u),
            ),
            const SizedBox(height: Space.x12),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (v) => Validators.required(v, 'Name'),
            ),
            const SizedBox(height: Space.x8),
            SwitchRow(title: 'Visible to customers', value: _active, onChanged: (v) => setState(() => _active = v)),
            const SizedBox(height: Space.x12),
            PrimaryButton(label: isNew ? 'Add category' : 'Save category', loading: _saving, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
