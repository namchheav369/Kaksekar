import 'live_listings_page.dart';

import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../core/demo/demo_store.dart';
import '../../shared/widgets/common_widgets.dart';
import '../../shared/widgets/order_card.dart';
import 'dashboard_widgets.dart';
import '../../shared/widgets/kaksekar_brand.dart';
import '../../shared/widgets/role_widgets.dart';

class FarmerDashboardPage extends StatelessWidget {
  const FarmerDashboardPage({
    super.key,
    required this.store,
    required this.onListings,
    required this.onOrders,
    required this.onSales,
  });

  final DemoStore store;
  final VoidCallback onListings;
  final VoidCallback onOrders;
  final VoidCallback onSales;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (_, _) {
      final requests = store.orders.where(
        (order) => order.status == DemoOrderStatus.requested,
      );
      final outstanding = store.orders
          .where(
            (order) =>
                order.status == DemoOrderStatus.delivered ||
                order.status == DemoOrderStatus.reported,
          )
          .fold<double>(0, (sum, order) => sum + order.total);
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        children: [
          KaksekarHeading(
            context.tr('Farmer dashboard'),
            context.tr('Your farm at a glance.'),
          ),
          const SizedBox(height: 12),
          KaksekarMarketBanner(farmer: true, onExplore: onOrders),
          const SizedBox(height: 12),
          DashboardMetrics(
            metrics: [
              (
                label: context.tr('Total TEST sales'),
                value:
                    'USD ${(store.verifiedSales + outstanding).toStringAsFixed(2)}',
                detail: null,
              ),
              (
                label: context.tr('Verified TEST sales'),
                value: 'USD ${store.verifiedSales.toStringAsFixed(2)}',
                detail: null,
              ),
              (
                label: context.tr('Outstanding TEST payments'),
                value: 'USD ${outstanding.toStringAsFixed(2)}',
                detail: null,
              ),
              (
                label: context.tr('Active listings'),
                value:
                    '${store.products.where((product) => !product.closed && product.stock > 0).length}',
                detail: context.tr('Pending requests: {count}', {
                  'count': requests.length,
                }),
              ),
            ],
          ),
          const SizedBox(height: 12),
          RoleChoices(
            items: [
              (
                label: context.tr('Manage listings'),
                selected: true,
                onTap: onListings,
              ),
              (
                label: context.tr('View orders'),
                selected: false,
                onTap: onOrders,
              ),
              (
                label: context.tr('View sales'),
                selected: false,
                onTap: onSales,
              ),
            ],
          ),
          const SizedBox(height: 18),
          SampleSalesTrend(onSales: onSales),
          const SizedBox(height: 22),
          TitleRow(text: context.tr('New requests')),
          const SizedBox(height: 10),
          if (requests.isEmpty)
            KaksekarEmptyState(
              icon: Icons.inbox_outlined,
              title: context.tr('No new requests.'),
            ),
          for (final order in requests)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OrderCard(
                order: order,
                action: Wrap(
                  spacing: 8,
                  children: [
                    TextButton(
                      onPressed: () async {
                        final yes = await showDialog<bool>(
                          context: context,
                          builder: (c) => AlertDialog(
                            title: Text(c.tr('Decline this request?')),
                            content: Text(order.id),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(c),
                                child: Text(c.tr('Back')),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.pop(c, true),
                                child: Text(c.tr('Decline')),
                              ),
                            ],
                          ),
                        );
                        if (yes == true && context.mounted) {
                          store.decline(order);
                        }
                      },
                      child: Text(context.tr('Decline')),
                    ),
                    FilledButton(
                      onPressed: () {
                        if (!store.accept(order)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(context.tr('Not enough stock')),
                            ),
                          );
                        }
                      },
                      child: Text(context.tr('Accept')),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 20),
          TitleRow(text: context.tr('Recent orders')),
          const SizedBox(height: 10),
          if (store.orders.isEmpty)
            KaksekarEmptyState(
              icon: Icons.receipt_long_outlined,
              title: context.tr('No orders yet.'),
            ),
          for (final order in store.orders.reversed.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OrderCard(order: order),
            ),
        ],
      );
    },
  );
}

class SalesPage extends StatelessWidget {
  const SalesPage({super.key, required this.store});
  final DemoStore store;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (_, child) => ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      children: [
        KaksekarHeading(
          context.tr('Sales overview'),
          context.tr('Sales and payments by currency.'),
        ),
        const SizedBox(height: 16),
        Stats(
          products: store.products
              .where((product) => !product.closed && product.stock > 0)
              .length,
          orders: store.orders.length,
          sales: store.verifiedSales,
        ),
        const SizedBox(height: 16),
        const SampleSalesTrend(),
        const SizedBox(height: 20),
        ...store.orders.map(
          (o) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OrderCard(order: o),
          ),
        ),
      ],
    ),
  );
}

class DemoListingsPage extends StatefulWidget {
  const DemoListingsPage({super.key, required this.store});

  final DemoStore store;

  @override
  State<DemoListingsPage> createState() => _DemoListingsPageState();
}

class _DemoListingsPageState extends State<DemoListingsPage> {
  DemoStore get store => widget.store;
  String filter = 'All';
  String status(DemoProduct p) => p.closed
      ? 'Closed'
      : p.stock <= 0
      ? 'Out of stock'
      : 'Active';
  Future<void> editListing([DemoProduct? product]) async {
    final data = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => ListingEditor(
          demo: true,
          initial: product == null
              ? null
              : {
                  'title': product.title,
                  'availableQty': product.stock,
                  'price': product.price,
                },
        ),
      ),
    );
    if (data == null || !mounted) return;
    store.saveListing(
      product,
      data['title'],
      data['price'],
      data['availableQty'],
    );
    setState(() => filter = 'All');
  }

  Future<void> close(DemoProduct product) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(c.tr('Close this listing?')),
        content: Text(c.demoText(product.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(c.tr('Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(c.tr('Close')),
          ),
        ],
      ),
    );
    if (mounted && yes == true) store.closeListing(product);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      children: [
        KaksekarHeading(
          context.tr('My produce'),
          context.tr('Manage the produce you sell on Kaksekar.'),
        ),
        const SizedBox(height: 14),
        RoleChoices(
          scrollable: true,
          items: [
            for (final label in ['All', 'Active', 'Out of stock', 'Closed'])
              (
                label: context.tr(label),
                selected: filter == label,
                onTap: () => setState(() => filter = label),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (!store.products.any((p) => filter == 'All' || status(p) == filter))
          KaksekarEmptyState(
            icon: Icons.eco_outlined,
            title: context.tr('No listings found.'),
          ),
        for (final product in store.products.where(
          (p) => filter == 'All' || status(p) == filter,
        ))
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: ListTile(
                minTileHeight: 72,
                contentPadding: const EdgeInsetsDirectional.fromSTEB(
                  12,
                  8,
                  8,
                  8,
                ),
                onTap: product.closed ? null : () => editListing(product),
                trailing: product.closed
                    ? KaksekarStatusLabel(
                        context.tr('Closed'),
                        tone: KaksekarTone.neutral,
                        compact: true,
                      )
                    : IconButton(
                        tooltip: context.tr('Close'),
                        onPressed: () => close(product),
                        icon: const Icon(Icons.close_rounded, size: 20),
                      ),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox.square(
                    dimension: 52,
                    child: product.photo == null
                        ? ColoredBox(
                            color: Theme.of(context)
                                .colorScheme
                                .primaryContainer,
                            child: Icon(
                              Icons.eco_outlined,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          )
                        : Image.asset(
                            product.photo!,
                            fit: BoxFit.cover,
                            excludeFromSemantics: true,
                          ),
                  ),
                ),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.demoText(product.title),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    if (!product.closed) ...[
                      const SizedBox(width: 6),
                      KaksekarStatusLabel(
                        context.tr(status(product)),
                        tone: product.stock > 0
                            ? KaksekarTone.success
                            : KaksekarTone.danger,
                        compact: true,
                      ),
                    ],
                  ],
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '\$${product.price.toStringAsFixed(2)} / ${context.demoText(product.unit)} · '
                    '${context.tr('Stock: {quantity}', {'quantity': product.stock})}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 6),
        FilledButton.icon(
          onPressed: () => editListing(),
          icon: const Icon(Icons.add_rounded),
          label: Text(context.tr('Add produce')),
        ),
      ],
    ),
  );
}
