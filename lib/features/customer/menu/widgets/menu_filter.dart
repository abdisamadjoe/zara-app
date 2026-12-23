import 'package:flutter/material.dart';

import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/rows.dart';

enum MenuSort {
  name('Name'),
  popular('Popular first'),
  cheapest('Lowest price first'),
  dearest('Highest price first');

  const MenuSort(this.label);
  final String label;
}

typedef MenuFilter = ({MenuSort sort, bool offersOnly});

const noFilter = (sort: MenuSort.name, offersOnly: false);

/// Null when dismissed without choosing.
Future<MenuFilter?> showMenuFilter(BuildContext context, MenuFilter current) => showModalBottomSheet<MenuFilter>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _FilterSheet(current),
);

class _FilterSheet extends StatefulWidget {
  const _FilterSheet(this.current);
  final MenuFilter current;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late MenuSort _sort = widget.current.sort;
  late bool _offersOnly = widget.current.offersOnly;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(Space.x16, 0, Space.x16, Space.x16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(child: Text('Sort and filter', style: AppText.bar)),
              TextButton(
                style: flushRight,
                onPressed: () => Navigator.pop(context, noFilter),
                child: const Text('Clear'),
              ),
            ],
          ),
          SwitchRow(
            title: 'Only dishes on offer',
            value: _offersOnly,
            onChanged: (v) => setState(() => _offersOnly = v),
          ),
          const Divider(),
          RadioGroup<MenuSort>(
            groupValue: _sort,
            onChanged: (v) => setState(() => _sort = v ?? _sort),
            child: Column(
              children: [
                for (final s in MenuSort.values)
                  MergeSemantics(
                    child: ActionRow(
                      title: s.label,
                      onTap: () => setState(() => _sort = s),
                      trailing: Radio<MenuSort>(value: s),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Space.x8),
          PrimaryButton(
            label: 'Show dishes',
            onPressed: () => Navigator.pop(context, (sort: _sort, offersOnly: _offersOnly)),
          ),
        ],
      ),
    ),
  );
}
