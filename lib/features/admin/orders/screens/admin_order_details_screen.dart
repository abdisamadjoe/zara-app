import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/phone.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/widgets/page_bar.dart';
import '../../../../models/order.dart';
import '../../../../services/service_providers.dart';
import '../../../customer/orders/providers/order_providers.dart';
import '../../../customer/orders/widgets/order_summary.dart';
import '../../../customer/orders/widgets/status_timeline.dart';

class AdminOrderDetailsScreen extends ConsumerStatefulWidget {
  const AdminOrderDetailsScreen({super.key, required this.orderId});
  final String orderId;
  @override
  ConsumerState<AdminOrderDetailsScreen> createState() => _AdminOrderDetailsScreenState();
}

class _AdminOrderDetailsScreenState extends ConsumerState<AdminOrderDetailsScreen> {
  bool _busy = false;

  Future<void> _setStatus(AppOrder o, OrderStatus status, {String? reason}) async {
    setState(() => _busy = true);
    await attempt(context, () => ref.read(orderRepositoryProvider).setStatus(o.id, status, reason: reason));
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _cancel(AppOrder o) async {
    final reason = await promptText(
      context,
      title: 'Cancel this order?',
      message: '${o.customerName} sees the reason you give.',
      fieldLabel: 'Reason',
      confirmLabel: 'Cancel order',
      cancelLabel: 'Keep order',
      validator: (v) => Validators.required(v, 'A reason'),
      danger: true,
    );
    if (reason != null && mounted) await _setStatus(o, OrderStatus.cancelled, reason: reason);
  }

  @override
  Widget build(BuildContext context) {
    final order = ref.watch(orderProvider(widget.orderId));
    final loaded = order.value;
    final next = loaded?.status.next;
    return Scaffold(
      appBar: PageBar(
        loaded == null ? 'Order' : 'Order ${loaded.displayNumber}',
        actions: [
          if (next != null)
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppColors.danger),
              onPressed: _busy ? null : () => _cancel(loaded!),
              child: const Text('Cancel order'),
            ),
        ],
      ),
      body: AsyncView<AppOrder?>(
        value: order,
        onRetry: () => ref.invalidate(orderProvider(widget.orderId)),
        builder: (o) {
          if (o == null) return const EmptyState(icon: LucideIcons.receiptText, title: 'This order was not found');
          return ListView(
            padding: PageLayout.insets(context),
            children: [
              StatusTimeline(order: o, forStaff: true),
              const SizedBox(height: Space.x24),
              OrderSummary(
                order: o,
                onCall: o.customerPhone.isEmpty ? null : () => callPhone(context, o.customerPhone),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: next == null
          ? null
          : BottomBar(
              child: PrimaryButton(
                label: loaded!.status.nextActionLabel,
                loading: _busy,
                onPressed: () => _setStatus(loaded, next),
              ),
            ),
    );
  }
}
