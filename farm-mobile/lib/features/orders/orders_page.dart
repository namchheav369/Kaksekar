import 'test_payment_views.dart';

import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../core/demo/demo_store.dart';
import '../../shared/widgets/order_card.dart';
import '../../shared/widgets/kaksekar_brand.dart';
import '../../shared/widgets/role_widgets.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key, required this.store});
  final DemoStore store;

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  DemoOrderStatus? _filter;
  DemoStore get store => widget.store;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (_, child) {
      final orders = store.orders.where(
        (order) => _filter == null || order.status == _filter,
      );
      final farmer = store.activeRole == DemoRole.farmer;
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        children: [
          KaksekarHeading(
            context.tr(
              store.activeRole == DemoRole.farmer
                  ? 'Incoming orders'
                  : 'My orders',
            ),
            context.tr(
              farmer
                  ? 'Respond to buyer requests and track deliveries.'
                  : 'Follow requests, deliveries and payments.',
            ),
          ),
          const SizedBox(height: 14),
          RoleChoices(
            scrollable: true,
            items: [
              for (final status in <DemoOrderStatus?>[
                null,
                ...DemoOrderStatus.values,
              ])
                (
                  label: status == null
                      ? context.tr('All')
                      : orderStatus(context, status),
                  selected: _filter == status,
                  onTap: () => setState(() => _filter = status),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (orders.isEmpty)
            KaksekarEmptyState(
              icon: Icons.receipt_long_outlined,
              title: context.tr('No orders yet.'),
            ),

          ...orders.map(
            (o) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OrderCard(order: o, action: _action(context, o)),
            ),
          ),
        ],
      );
    },
  );

  Future<void> _confirmDecision(
    BuildContext context,
    DemoOrder order,
    bool decline,
  ) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 480),
      builder: (c) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                c.tr(
                  decline
                      ? 'Decline this request?'
                      : 'Cancel this order request?',
                ),
                style: Theme.of(c).textTheme.headlineSmall,
              ),
              const SizedBox(height: 14),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.receipt_long_outlined),
                  title: Text(c.demoText(order.product.title)),
                  subtitle: Text(order.id),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(c).colorScheme.error,
                ),
                onPressed: () => Navigator.pop(c, true),
                child: Text(c.tr(decline ? 'Decline' : 'Cancel request')),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.pop(c),
                child: Text(c.tr('Go back')),
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed != true || !mounted) return;
    if (decline) {
      store.decline(order);
    } else {
      store.cancel(order);
    }
  }

  Widget? _action(BuildContext context, DemoOrder order) {
    final role = store.activeRole;
    if (role == DemoRole.buyer && order.status == DemoOrderStatus.requested) {
      return OutlinedButton(
        onPressed: () => _confirmDecision(context, order, false),
        child: Text(context.tr('Cancel request')),
      );
    }
    if (role == DemoRole.farmer && order.status == DemoOrderStatus.requested) {
      return Wrap(
        spacing: 8,
        children: [
          OutlinedButton(
            onPressed: () => _confirmDecision(context, order, true),
            child: Text(context.tr('Decline')),
          ),
          FilledButton(
            onPressed: () {
              if (!store.accept(order)) {
                _feedback(context, 'Not enough stock');
              }
            },
            child: Text(context.tr('Accept')),
          ),
        ],
      );
    }
    if (order.status == DemoOrderStatus.accepted) {
      return FilledButton(
        onPressed: () => _confirmDelivery(context, order, role),
        child: Text(context.tr('Confirm delivery')),
      );
    }
    if (role == DemoRole.farmer && order.status == DemoOrderStatus.reported) {
      return OutlinedButton(
        onPressed: () => store.verifyPayment(order),
        child: Text(context.tr('Simulate TEST verification')),
      );
    }
    if (role == DemoRole.buyer && order.status == DemoOrderStatus.delivered) {
      return TextButton(
        onPressed: () => _reportPayment(context, order),
        child: Text(context.tr('TEST payment')),
      );
    }
    if (order.status == DemoOrderStatus.completed) {
      return TextButton(
        onPressed: () => showTestReceipt(context, order.id, {
          'Listing': context.demoText(order.product.title),
          'Confirmed quantity':
              '${order.deliveredQuantity} ${context.demoText(order.product.unit)}',
          'Unit price': 'USD ${order.unitPrice.toStringAsFixed(2)}',
          'Final total': 'USD ${order.total.toStringAsFixed(2)}',
          if (order.paymentReference != null)
            'Reference': order.paymentReference!,
        }),
        child: Text(context.tr('TEST transaction receipt')),
      );
    }
    return null;
  }

  Future<void> _confirmDelivery(
    BuildContext context,
    DemoOrder order,
    DemoRole role,
  ) async {
    var entered =
        (order.deliveredQuantity > 0 ? order.deliveredQuantity : order.quantity)
            .toString();
    final form = GlobalKey<FormState>();
    final quantity = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.tr('Confirm delivery')),
        content: Form(
          key: form,
          child: TextFormField(
            initialValue: entered,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: dialogContext.tr('Delivered quantity'),
            ),
            onChanged: (value) => entered = value,
            validator: (value) {
              final quantity = double.tryParse(value?.trim() ?? '');
              return quantity == null ||
                      !quantity.isFinite ||
                      quantity <= 0 ||
                      quantity > order.quantity
                  ? dialogContext.tr('Invalid quantity')
                  : null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(dialogContext.tr('Cancel')),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) {
                Navigator.pop(dialogContext, double.parse(entered.trim()));
              }
            },
            child: Text(dialogContext.tr('Submit')),
          ),
        ],
      ),
    );
    if (quantity != null && mounted && role == store.activeRole) {
      store.confirmDelivery(order, role, quantity);
    }
  }

  Future<void> _reportPayment(BuildContext context, DemoOrder order) async {
    final result = await collectTestReport(
      context,
      order.id,
      'TEST-${order.id}',
      order.total,
      'USD',
      demo: true,
    );
    if (result != null &&
        context.mounted &&
        !store.reportPayment(order, result.$1)) {
      _feedback(context, 'Enter a unique TEST payment reference.');
    }
  }

  void _feedback(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.tr(message))));
  }
}
