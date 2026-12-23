import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../core/demo/demo_store.dart';
import 'kaksekar_brand.dart';

String orderStatus(BuildContext context, DemoOrderStatus s) => switch (s) {
  DemoOrderStatus.requested => context.tr('Awaiting acceptance'),
  DemoOrderStatus.accepted => context.tr('Accepted'),
  DemoOrderStatus.delivered => context.tr('Awaiting payment'),
  DemoOrderStatus.reported => context.tr('Awaiting verification'),
  DemoOrderStatus.completed => context.tr('Completed'),
  DemoOrderStatus.cancelled => context.tr('Cancelled'),
  DemoOrderStatus.declined => context.tr('Declined'),
};

KaksekarTone _demoStatusTone(DemoOrderStatus s) => switch (s) {
  DemoOrderStatus.requested => KaksekarTone.warning,
  DemoOrderStatus.accepted => KaksekarTone.info,
  DemoOrderStatus.delivered || DemoOrderStatus.reported => KaksekarTone.warning,
  DemoOrderStatus.completed => KaksekarTone.success,
  DemoOrderStatus.cancelled || DemoOrderStatus.declined => KaksekarTone.danger,
};

class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, this.action});
  final DemoOrder order;
  final Widget? action;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qty =
        (order.deliveredQuantity > 0 && order.status != DemoOrderStatus.accepted
                ? order.deliveredQuantity
                : order.quantity)
            .toString()
            .replaceFirst(RegExp(r'\.0$'), '');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Flexible(
                  child: KaksekarStatusLabel(
                    orderStatus(context, order.status),
                    tone: _demoStatusTone(order.status),
                    compact: true,
                  ),
                ),
                const SizedBox(width: 8),
                Text(order.id, style: theme.textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox.square(
                    dimension: 48,
                    child: order.product.photo != null
                        ? Image.asset(
                            order.product.photo!,
                            fit: BoxFit.cover,
                            excludeFromSemantics: true,
                          )
                        : ColoredBox(
                            color: theme.colorScheme.primaryContainer,
                            child: Icon(
                              Icons.eco_outlined,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.demoText(order.product.title),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$qty ${context.demoText(order.product.unit)}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'USD ${order.total.toStringAsFixed(2)}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            if (action != null) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(height: 1),
              ),
              Align(alignment: AlignmentDirectional.centerEnd, child: action),
            ],
          ],
        ),
      ),
    );
  }
}
