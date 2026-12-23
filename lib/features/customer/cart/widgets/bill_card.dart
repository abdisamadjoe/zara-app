import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/utils/pricing.dart';
import '../providers/cart_providers.dart';

/// The promo code, then what the order comes to.
class BillCard extends StatelessWidget {
  const BillCard({super.key, required this.pricing});
  final CartPricing pricing;

  @override
  Widget build(BuildContext context) {
    final t = pricing.totals;
    return Container(
      padding: const EdgeInsets.fromLTRB(Space.x16, Space.x4, Space.x16, Space.x12),
      decoration: BoxDecoration(
        borderRadius: Corner.card,
        border: Border.all(color: AppColors.cardLine),
      ),
      child: Column(
        children: [
          _PromoCode(applied: pricing.promoCode),
          const Divider(color: AppColors.sunken),
          const SizedBox(height: Space.x8),
          BillRows(t),
        ],
      ),
    );
  }
}

/// Subtotal to total, for the cart and for an order.
class BillRows extends StatelessWidget {
  const BillRows(this.totals, {super.key});
  final OrderTotals totals;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _Row('Subtotal', Money.format(totals.subtotal)),
      if (totals.discount > 0) _Row('Discount', '−${Money.format(totals.discount)}', color: AppColors.accent),
      _Row('Delivery Fee', totals.deliveryFee == 0 ? 'Free' : Money.format(totals.deliveryFee)),
      if (totals.serviceFee > 0) _Row('Service Fee', Money.format(totals.serviceFee)),
      const Padding(
        padding: EdgeInsets.symmetric(vertical: Space.x8),
        child: Divider(color: AppColors.sunken),
      ),
      MergeSemantics(
        child: Row(
          children: [
            const Text('Total', style: AppText.section),
            const SizedBox(width: Space.x16),
            Expanded(
              child: Text(
                Money.format(totals.total),
                textAlign: TextAlign.end,
                style: AppText.figureTotal.copyWith(color: AppColors.accent),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.color});
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final style = AppText.caption.copyWith(color: AppColors.textSecondary);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: MergeSemantics(
        child: Row(
          children: [
            Expanded(child: Text(label, style: style)),
            const SizedBox(width: Space.x16),
            Text(value, style: style.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}

class _PromoCode extends ConsumerStatefulWidget {
  const _PromoCode({required this.applied});

  /// The code in use, or empty.
  final String applied;

  @override
  ConsumerState<_PromoCode> createState() => _PromoCodeState();
}

class _PromoCodeState extends ConsumerState<_PromoCode> {
  final _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _apply() {
    final error = applyPromoCode(ref, _code.text);
    setState(() => _error = error);
    if (error == null) {
      _code.clear();
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    const icon = Icon(LucideIcons.tag, size: 20, color: AppColors.text);
    if (widget.applied.isNotEmpty) {
      return Row(
        children: [
          icon,
          const SizedBox(width: Space.x12),
          Expanded(child: Text('${widget.applied} applied', style: AppText.label)),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
              padding: const EdgeInsets.only(left: Space.x12),
            ),
            onPressed: () => ref.read(promoCodeProvider.notifier).clear(),
            child: const Text('Remove'),
          ),
        ],
      );
    }
    const none = InputBorder.none;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            icon,
            const SizedBox(width: Space.x12),
            Expanded(
              child: TextField(
                controller: _code,
                style: AppText.label,
                textCapitalization: TextCapitalization.characters,
                autocorrect: false,
                enableSuggestions: false,
                inputFormatters: [LengthLimitingTextInputFormatter(24)],
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _apply(),
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                decoration: InputDecoration(
                  hintText: 'Promo Code',
                  hintStyle: AppText.label,
                  filled: false,
                  border: none,
                  enabledBorder: none,
                  focusedBorder: none,
                  contentPadding: const EdgeInsets.symmetric(vertical: Space.x12),
                  constraints: const BoxConstraints(minHeight: Space.x48),
                ),
              ),
            ),
            TextButton(
              style: TextButton.styleFrom(padding: const EdgeInsets.only(left: Space.x12)),
              onPressed: _apply,
              child: const Text('Apply'),
            ),
          ],
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.x8),
            child: Semantics(
              liveRegion: true,
              child: Text(_error!, style: AppText.caption.copyWith(color: AppColors.danger)),
            ),
          ),
      ],
    );
  }
}
