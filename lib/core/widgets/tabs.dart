import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../theme/app_tokens.dart';

/// Scrolling filter: menu categories, order statuses. The chosen one is kept in view.
class FilterTabs<T> extends StatefulWidget {
  const FilterTabs({super.key, required this.items, required this.selected, required this.onSelected});

  final List<(T, String)> items;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  State<FilterTabs<T>> createState() => _FilterTabsState<T>();
}

class _FilterTabsState<T> extends State<FilterTabs<T>> {
  final _selectedKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _reveal();
  }

  @override
  void didUpdateWidget(covariant FilterTabs<T> old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected || old.items.length != widget.items.length) _reveal();
  }

  void _reveal() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final target = _selectedKey.currentContext;
    if (target != null && target.mounted) {
      Scrollable.ensureVisible(target, alignment: 0.5, duration: Motion.of(target), curve: Motion.curve);
    }
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: SizedBox(
        width: double.infinity,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: PageLayout.margin(context) - Space.x12),
          child: Row(
            children: [
              for (final (value, label) in widget.items)
                _Tab(
                  key: value == widget.selected ? _selectedKey : null,
                  label: label,
                  selected: value == widget.selected,
                  onTap: () => widget.onSelected(value),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({super.key, required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: AnimatedContainer(
          duration: Motion.of(context),
          constraints: const BoxConstraints(minHeight: Space.x48, minWidth: Space.x48),
          margin: const EdgeInsets.symmetric(horizontal: Space.x12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(width: 2, color: selected ? AppColors.accent : Colors.transparent)),
          ),
          child: Text(label, style: AppText.label.copyWith(color: selected ? AppColors.text : AppColors.textSecondary)),
        ),
      ),
    );
  }
}

/// Two or three choices that swap what is below them.
class SegmentTabs<T> extends StatelessWidget {
  const SegmentTabs({super.key, required this.items, required this.selected, required this.onSelected});

  final List<(T, String)> items;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Space.x4),
      decoration: const BoxDecoration(color: AppColors.sunken, borderRadius: Corner.control),
      child: Row(
        children: [
          for (final (value, label) in items)
            Expanded(
              child: Semantics(
                button: true,
                selected: value == selected,
                child: Material(
                  color: value == selected ? AppColors.page : Colors.transparent,
                  borderRadius: Corner.tag,
                  child: InkWell(
                    borderRadius: Corner.tag,
                    onTap: () => onSelected(value),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: Space.x48),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: Space.x8),
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: AppText.label.copyWith(
                          color: value == selected ? AppColors.text : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
