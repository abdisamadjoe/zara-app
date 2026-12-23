import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/providers/catalog_providers.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/dates.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/rows.dart';
import '../../../../core/widgets/tabs.dart';
import '../../../../core/widgets/page_bar.dart';
import '../../../../models/offer.dart';
import '../../../../services/service_providers.dart';
import '../../widgets/image_picker_field.dart';

class OfferFormScreen extends ConsumerWidget {
  const OfferFormScreen({super.key, this.offerId});
  final String? offerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (offerId == null) return const _OfferForm(offer: null);
    final offers = ref.watch(offersProvider);
    final offer = offers.value?.where((o) => o.id == offerId).firstOrNull;
    if (offer != null) return _OfferForm(offer: offer);
    return Scaffold(
      appBar: const PageBar('Edit offer'),
      body: AsyncView<List<Offer>>(
        value: offers,
        onRetry: () => ref.invalidate(offersProvider),
        builder: (_) => const EmptyState(icon: LucideIcons.tag, title: 'This offer was not found'),
      ),
    );
  }
}

/// What an offer covers.
enum _Scope { dishes, category, everything }

class _OfferForm extends ConsumerStatefulWidget {
  const _OfferForm({required this.offer});
  final Offer? offer;
  @override
  ConsumerState<_OfferForm> createState() => _OfferFormState();
}

class _OfferFormState extends ConsumerState<_OfferForm> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.offer?.title ?? '');
  late final _subtitle = TextEditingController(text: widget.offer?.subtitle ?? '');
  late final _percent = TextEditingController(text: widget.offer == null ? '' : '${widget.offer!.discountPercent}');
  late final _code = TextEditingController(text: widget.offer?.code ?? '');
  late String _imageUrl = widget.offer?.imageUrl ?? '';
  late _Scope _scope = widget.offer?.categoryId != null
      ? _Scope.category
      : (widget.offer != null && widget.offer!.code.isNotEmpty && widget.offer!.foodIds.isEmpty)
      ? _Scope.everything
      : _Scope.dishes;
  late String? _categoryId = widget.offer?.categoryId;
  late Set<String> _foodIds = {...?widget.offer?.foodIds};
  late DateTimeRange _range = widget.offer == null
      ? DateTimeRange(start: DateTime.now(), end: DateTime.now().add(const Duration(days: 7)))
      : DateTimeRange(start: widget.offer!.startsAt, end: widget.offer!.endsAt);
  late bool _active = widget.offer?.isActive ?? true;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _subtitle.dispose();
    _percent.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
      initialDateRange: _range,
    );
    if (picked != null) {
      // Runs from the start of the first day to the end of the last.
      setState(
        () => _range = DateTimeRange(
          start: DateTime(picked.start.year, picked.start.month, picked.start.day),
          end: DateTime(picked.end.year, picked.end.month, picked.end.day, 23, 59, 59),
        ),
      );
    }
  }

  Future<void> _pickFoods() async {
    final foods = ref.read(allFoodsProvider).value ?? const [];
    final selected = {..._foodIds};
    final result = await showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.x16, 0, Space.x4, Space.x8),
              child: Row(
                children: [
                  const Expanded(child: Text('Choose dishes', style: AppText.bar)),
                  TextButton(onPressed: () => Navigator.pop(ctx, selected), child: const Text('Done')),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final f in foods)
                    CheckboxListTile(
                      value: selected.contains(f.id),
                      contentPadding: const EdgeInsets.symmetric(horizontal: Space.x16),
                      title: Text(f.name),
                      onChanged: (v) => setSheet(() => v! ? selected.add(f.id) : selected.remove(f.id)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (result != null) setState(() => _foodIds = result);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final code = Offer.cleanCode(_code.text);
    final others = ref.read(offersProvider).value ?? const <Offer>[];
    if (code.isNotEmpty && others.any((o) => o.code == code && o.id != widget.offer?.id)) {
      showSnack(context, 'Another offer already uses the code $code', error: true);
      return;
    }
    if (_scope == _Scope.everything && code.isEmpty) {
      showSnack(context, 'An offer on the whole menu needs a code', error: true);
      return;
    }
    if (_scope == _Scope.category && _categoryId == null) {
      showSnack(context, 'Choose a category', error: true);
      return;
    }
    if (_scope == _Scope.dishes && _foodIds.isEmpty) {
      showSnack(context, 'Choose at least one dish', error: true);
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(menuRepositoryProvider)
          .saveOffer(
            Offer(
              id: widget.offer?.id ?? '',
              title: _title.text.trim(),
              subtitle: _subtitle.text.trim(),
              imageUrl: _imageUrl,
              discountPercent: int.parse(_percent.text.trim()),
              foodIds: _scope == _Scope.dishes ? _foodIds.toList() : const [],
              categoryId: _scope == _Scope.category ? _categoryId : null,
              code: code,
              startsAt: _range.start,
              endsAt: _range.end,
              isActive: _active,
            ),
          );
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final ok = await confirm(
      context,
      title: 'Delete ${widget.offer!.title}?',
      message: 'Prices go back to normal. To stop it for a while, turn it off instead.',
      confirmLabel: 'Delete',
      danger: true,
    );
    if (!ok || !mounted) return;
    final deleted = await attempt(context, () => ref.read(menuRepositoryProvider).deleteOffer(widget.offer!.id));
    if (deleted && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final cats = ref.watch(categoriesProvider).value ?? const [];
    final foods = ref.watch(allFoodsProvider).value ?? const [];
    final chosen = foods.where((f) => _foodIds.contains(f.id)).map((f) => f.name).join(', ');
    final isNew = widget.offer == null;
    const gap = SizedBox(height: Space.x12);

    return Scaffold(
      appBar: PageBar(
        isNew ? 'Add offer' : 'Edit offer',
        actions: [
          if (!isNew)
            IconButton(
              tooltip: 'Delete offer',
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
            ImagePickerField(
              url: _imageUrl,
              folder: 'offer_images',
              height: 144,
              onChanged: (u) => setState(() => _imageUrl = u),
            ),
            const SizedBox(height: Space.x16),
            TextFormField(
              controller: _percent,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Percent off', helperText: 'From 1 to 90'),
              validator: Validators.percent,
            ),
            gap,
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Title',
                helperText: 'Shown on the home page above the percentage',
              ),
              validator: (v) => Validators.required(v, 'Title'),
            ),
            gap,
            TextFormField(
              controller: _subtitle,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Second line',
                helperText: 'Optional. Shown below the percentage, for example what it covers',
              ),
            ),
            gap,
            TextFormField(
              controller: _code,
              textCapitalization: TextCapitalization.characters,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'Promo code',
                helperText:
                    'Optional. With a code, only customers who type it in the cart get the offer, '
                    'and it is not shown on the home page',
              ),
            ),
            const SizedBox(height: Space.x24),
            const SectionTitle('Applies to'),
            SegmentTabs<_Scope>(
              items: const [
                (_Scope.dishes, 'Dishes'),
                (_Scope.category, 'Category'),
                (_Scope.everything, 'Whole menu'),
              ],
              selected: _scope,
              onSelected: (v) => setState(() => _scope = v),
            ),
            gap,
            if (_scope == _Scope.everything)
              const Text('Every dish on the menu, for customers with the promo code.', style: AppText.support)
            else if (_scope == _Scope.category)
              DropdownButtonFormField<String>(
                isExpanded: true,
                style: AppText.body,
                initialValue: cats.any((c) => c.id == _categoryId) ? _categoryId : null,
                icon: const Icon(LucideIcons.chevronDown, size: 20),
                decoration: const InputDecoration(labelText: 'Category'),
                items: [for (final c in cats) DropdownMenuItem(value: c.id, child: Text(c.name))],
                onChanged: (v) => setState(() => _categoryId = v),
              )
            else
              ActionRow(
                title: switch (_foodIds.length) {
                  0 => 'Choose dishes',
                  1 => '1 dish',
                  final n => '$n dishes',
                },
                subtitle: chosen,
                onTap: _pickFoods,
              ),
            const SizedBox(height: Space.x24),
            const SectionTitle('Dates'),
            ActionRow(
              icon: LucideIcons.calendarDays,
              title: '${Dates.day(_range.start)} to ${Dates.day(_range.end)}',
              onTap: _pickDates,
            ),
            const Divider(),
            SwitchRow(
              title: 'Active',
              subtitle: 'Turn off to pause it without deleting it',
              value: _active,
              onChanged: (v) => setState(() => _active = v),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomBar(
        child: PrimaryButton(label: isNew ? 'Add offer' : 'Save offer', loading: _saving, onPressed: _save),
      ),
    );
  }
}
