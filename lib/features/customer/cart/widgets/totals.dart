import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/utils/pricing.dart';
import '../../../../core/widgets/docket.dart';

/// The money part of a docket: subtotal, discount, delivery and service, then the total on its own.
List<List<Widget>> totalsGroups(OrderTotals totals) => [
  [
    DocketRow('Subtotal', Money.format(totals.subtotal)),
    if (totals.discount > 0) DocketRow('Discount', '−${Money.format(totals.discount)}', valueColor: AppColors.accent),
    DocketRow('Delivery fee', totals.deliveryFee == 0 ? 'Free' : Money.format(totals.deliveryFee)),
    if (totals.serviceFee > 0) DocketRow('Service fee', Money.format(totals.serviceFee)),
  ],
  [DocketRow('Total', Money.format(totals.total), total: true)],
];
