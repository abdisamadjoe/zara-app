import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/rows.dart';
import '../../../../models/food.dart';

/// The text fields behind one size or extra.
class OptionFields {
  OptionFields([FoodOption? o])
    : name = TextEditingController(text: o?.name ?? ''),
      adds = TextEditingController(text: o == null ? '' : Money.toInput(o.adds));
  final TextEditingController name;
  final TextEditingController adds;

  void dispose() {
    name.dispose();
    adds.dispose();
  }

  FoodOption toOption({bool free = false}) => FoodOption(name.text.trim(), free ? 0 : Money.parse(adds.text) ?? 0);
}

/// A list of sizes or extras the owner can add to and remove from.
class OptionsEditor extends StatelessWidget {
  const OptionsEditor({
    super.key,
    required this.title,
    required this.help,
    required this.addLabel,
    required this.fields,
    required this.onAdd,
    required this.onRemove,
    this.firstIsFree = false,
  });

  final String title;
  final String help;
  final String addLabel;
  final List<OptionFields> fields;
  final VoidCallback onAdd;
  final ValueChanged<OptionFields> onRemove;

  /// The first size is the normal one and costs what the dish costs.
  final bool firstIsFree;

  String? _name(OptionFields f) {
    final name = f.name.text.trim().toLowerCase();
    if (name.isEmpty) return 'Name is required';
    return fields.where((o) => o.name.text.trim().toLowerCase() == name).length > 1 ? 'Already in the list' : null;
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SectionTitle(title),
      Text(help, style: AppText.support),
      for (final (i, f) in fields.indexed)
        Padding(
          key: ObjectKey(f),
          padding: const EdgeInsets.only(top: Space.x12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: TextFormField(
                  controller: f.name,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (_) => _name(f),
                ),
              ),
              const SizedBox(width: Space.x8),
              Expanded(
                flex: 2,
                child: firstIsFree && i == 0
                    ? const InputDecorator(
                        decoration: InputDecoration(labelText: 'Adds'),
                        child: Text('Nothing'),
                      )
                    : TextFormField(
                        controller: f.adds,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(labelText: 'Adds, ${Money.currency}'),
                        validator: Validators.money,
                      ),
              ),
              IconButton(
                tooltip: 'Remove ${f.name.text.isEmpty ? 'this line' : f.name.text}',
                icon: const Icon(LucideIcons.x, size: 20),
                onPressed: () => onRemove(f),
              ),
            ],
          ),
        ),
      TextButton.icon(
        style: TextButton.styleFrom(padding: const EdgeInsets.only(right: Space.x12)),
        onPressed: onAdd,
        icon: const Icon(LucideIcons.plus, size: 18),
        label: Text(addLabel),
      ),
    ],
  );
}
