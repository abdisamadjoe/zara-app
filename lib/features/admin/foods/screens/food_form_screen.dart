import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/providers/catalog_providers.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/rows.dart';
import '../../../../core/widgets/page_bar.dart';
import '../../../../models/food.dart';
import '../../../../services/service_providers.dart';
import '../../widgets/image_picker_field.dart';
import '../widgets/options_editor.dart';

/// Add a dish ([foodId] null) or edit one.
class FoodFormScreen extends ConsumerWidget {
  const FoodFormScreen({super.key, this.foodId});
  final String? foodId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (foodId == null) return const _FoodForm(food: null);
    final food = ref.watch(foodProvider(foodId!));
    final loaded = food.value;
    if (loaded != null) return _FoodForm(food: loaded);
    return Scaffold(
      appBar: const PageBar('Edit dish'),
      body: AsyncView<Food?>(
        value: food,
        onRetry: () => ref.invalidate(foodProvider(foodId!)),
        builder: (_) => const EmptyState(icon: LucideIcons.utensils, title: 'This dish was not found'),
      ),
    );
  }
}

class _FoodForm extends ConsumerStatefulWidget {
  const _FoodForm({required this.food});
  final Food? food;
  @override
  ConsumerState<_FoodForm> createState() => _FoodFormState();
}

class _FoodFormState extends ConsumerState<_FoodForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.food?.name ?? '');
  late final _description = TextEditingController(text: widget.food?.description ?? '');
  late final _price = TextEditingController(text: widget.food == null ? '' : Money.toInput(widget.food!.price));
  late final _discount = TextEditingController(
    text: widget.food?.discountPrice == null ? '' : Money.toInput(widget.food!.discountPrice!),
  );
  late final _rating = TextEditingController(
    text: (widget.food?.rating ?? 0) > 0 ? widget.food!.rating.toStringAsFixed(1) : '',
  );
  late final _calories = TextEditingController(
    text: (widget.food?.calories ?? 0) > 0 ? '${widget.food!.calories}' : '',
  );
  late final _sizes = [for (final s in widget.food?.sizes ?? const <FoodOption>[]) OptionFields(s)];
  late final _extras = [for (final e in widget.food?.extras ?? const <FoodOption>[]) OptionFields(e)];
  late String _imageUrl = widget.food?.imageUrl ?? '';
  late String? _categoryId = widget.food?.categoryId;
  late bool _available = widget.food?.isAvailable ?? true;
  late bool _popular = widget.food?.isPopular ?? false;
  bool _saving = false;

  bool get _isNew => widget.food == null;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _price.dispose();
    _discount.dispose();
    _rating.dispose();
    _calories.dispose();
    for (final f in [..._sizes, ..._extras]) {
      f.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final price = Money.parse(_price.text)!;
    final discount = Money.parse(_discount.text);
    if (discount != null && discount >= price) {
      showSnack(context, 'The sale price has to be lower than the price', error: true);
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(menuRepositoryProvider)
          .saveFood(
            Food(
              id: widget.food?.id ?? '',
              name: _name.text.trim(),
              description: _description.text.trim(),
              price: price,
              discountPrice: discount,
              categoryId: _categoryId!,
              imageUrl: _imageUrl,
              isAvailable: _available,
              isPopular: _popular,
              rating: double.tryParse(_rating.text.trim()) ?? 0,
              calories: int.tryParse(_calories.text.trim()) ?? 0,
              sizes: [for (final (i, s) in _sizes.indexed) s.toOption(free: i == 0)],
              extras: [for (final e in _extras) e.toOption()],
            ),
          );
      if (mounted) {
        showSnack(context, _isNew ? 'Dish added' : 'Dish saved');
        context.pop();
      }
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _addTo(List<OptionFields> list) => setState(() => list.add(OptionFields()));

  void _removeFrom(List<OptionFields> list, OptionFields f) {
    setState(() => list.remove(f));
    // The fields are still on screen until this frame is done.
    WidgetsBinding.instance.addPostFrameCallback((_) => f.dispose());
  }

  Future<void> _delete() async {
    final ok = await confirm(
      context,
      title: 'Delete ${widget.food!.name}?',
      message: 'It leaves the menu for good. Past orders still show it.',
      confirmLabel: 'Delete',
      danger: true,
    );
    if (!ok || !mounted) return;
    final deleted = await attempt(context, () => ref.read(menuRepositoryProvider).deleteFood(widget.food!.id));
    if (deleted && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final cats = ref.watch(categoriesProvider).value ?? const [];
    const gap = SizedBox(height: Space.x12);
    const amount = TextInputType.numberWithOptions(decimal: true);
    return Scaffold(
      appBar: PageBar(
        _isNew ? 'Add dish' : 'Edit dish',
        actions: [
          if (!_isNew)
            IconButton(
              tooltip: 'Delete dish',
              icon: const Icon(LucideIcons.trash2),
              onPressed: _saving ? null : _delete,
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: PageLayout.insets(context, bottom: Space.x24),
          children: [
            ImagePickerField(url: _imageUrl, folder: 'food_images', onChanged: (u) => setState(() => _imageUrl = u)),
            const SizedBox(height: Space.x16),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (v) => Validators.required(v, 'Name'),
            ),
            gap,
            TextFormField(
              controller: _description,
              minLines: 2,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Description',
                helperText: 'What is in it and what it comes with',
              ),
            ),
            gap,
            DropdownButtonFormField<String>(
              isExpanded: true,
              style: AppText.body,
              initialValue: cats.any((c) => c.id == _categoryId) ? _categoryId : null,
              icon: const Icon(LucideIcons.chevronDown, size: 20),
              decoration: const InputDecoration(labelText: 'Category'),
              items: [for (final c in cats) DropdownMenuItem(value: c.id, child: Text(c.name))],
              onChanged: (v) => setState(() => _categoryId = v),
              validator: (v) => v == null ? 'Choose a category' : null,
            ),
            gap,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _price,
                    keyboardType: amount,
                    decoration: InputDecoration(labelText: 'Price, ${Money.currency}'),
                    validator: Validators.money,
                  ),
                ),
                const SizedBox(width: Space.x12),
                Expanded(
                  child: TextFormField(
                    controller: _discount,
                    keyboardType: amount,
                    decoration: const InputDecoration(labelText: 'Sale price', helperText: 'Optional'),
                    validator: Validators.optionalMoney,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Space.x24),
            OptionsEditor(
              title: 'Sizes',
              help: 'Leave empty when the dish comes in one size. The first size costs the price above.',
              addLabel: 'Add a size',
              fields: _sizes,
              firstIsFree: true,
              onAdd: () => _addTo(_sizes),
              onRemove: (f) => _removeFrom(_sizes, f),
            ),
            const SizedBox(height: Space.x16),
            OptionsEditor(
              title: 'Extras',
              help: 'Things customers can add, like cheese.',
              addLabel: 'Add an extra',
              fields: _extras,
              onAdd: () => _addTo(_extras),
              onRemove: (f) => _removeFrom(_extras, f),
            ),
            const SizedBox(height: Space.x16),
            const SectionTitle('Facts'),
            const SizedBox(height: Space.x4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _rating,
                    keyboardType: amount,
                    decoration: const InputDecoration(labelText: 'Rating', helperText: 'Up to 5. Empty hides it'),
                    validator: Validators.optionalRating,
                  ),
                ),
                const SizedBox(width: Space.x12),
                Expanded(
                  child: TextFormField(
                    controller: _calories,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Calories', helperText: 'Empty hides it'),
                    validator: Validators.optionalWhole,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Space.x16),
            SwitchRow(
              title: 'Available',
              subtitle: 'Turn off when it runs out',
              value: _available,
              onChanged: (v) => setState(() => _available = v),
            ),
            const Divider(),
            SwitchRow(
              title: 'Popular',
              subtitle: 'Show it on the home page',
              value: _popular,
              onChanged: (v) => setState(() => _popular = v),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomBar(
        child: PrimaryButton(label: _isNew ? 'Add dish' : 'Save dish', loading: _saving, onPressed: _save),
      ),
    );
  }
}
