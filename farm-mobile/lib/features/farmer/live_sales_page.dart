import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../data/repositories/marketplace_repository.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/repositories/payment_dashboard_repository.dart';
import '../../shared/widgets/common_widgets.dart';
import '../../shared/widgets/kaksekar_brand.dart';
import '../../shared/widgets/role_widgets.dart';
import 'dashboard_widgets.dart';

class LiveSalesPage extends StatefulWidget {
  const LiveSalesPage({
    super.key,
    required this.dashboard,
    required this.marketplace,
    required this.orders,
    required this.active,
    required this.onListings,
    required this.onOrders,
    this.salesOnly = false,
    this.onSales,
    this.displayName,
  });

  final DashboardRepository dashboard;
  final MarketplaceRepository marketplace;
  final OrderRepository orders;
  final bool active;
  final bool salesOnly;
  final VoidCallback onListings;
  final VoidCallback onOrders;
  final VoidCallback? onSales;
  final String? displayName;

  @override
  State<LiveSalesPage> createState() => _LiveSalesPageState();
}

class _LiveSalesPageState extends State<LiveSalesPage> {
  bool busy = false;
  Map<String, dynamic>? sales;
  List<Map>? listings;
  List<Map>? orders;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void didUpdateWidget(covariant LiveSalesPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) load();
  }

  Future<T?> _read<T>(Future<T> Function() fetch) async {
    try {
      return await fetch();
    } catch (_) {
      return null;
    }
  }

  Future<void> load() async {
    if (busy) return;
    setState(() => busy = true);
    final (nextSales, nextListings, nextOrders) = await (
      _read(
        () async =>
            (await widget.dashboard.farmerSales()).data as Map<String, dynamic>,
      ),
      _read(
        () async => ((await widget.marketplace.mine()).data as List)
            .whereType<Map>()
            .toList(),
      ),
      _read(
        () async => ((await widget.orders.list()).data as List)
            .whereType<Map>()
            .toList(),
      ),
    ).wait;
    if (!mounted) return;
    setState(() {
      sales = nextSales;
      listings = nextListings;
      orders = nextOrders;
      busy = false;
    });
  }

  String _amounts(
    Iterable<Map>? rows,
    bool Function(Map) include,
    Object? fallback,
  ) {
    final totals = <String, double>{};
    final currencies = <String>{};
    for (final order in rows ?? const <Map>[]) {
      final currency = order['currency'];
      if (currency is! String || currency.isEmpty) continue;
      currencies.add(currency);
      if (!include(order)) continue;
      final raw = order['finalTotal'];
      final amount = raw is num ? raw.toDouble() : double.tryParse('$raw');
      if (amount == null || !amount.isFinite) continue;
      totals.update(
        currency,
        (total) => total + amount,
        ifAbsent: () => amount,
      );
    }
    if (totals.isEmpty) {
      return currencies.length > 1 ? '—' : '${fallback ?? '—'}';
    }
    final ordered = totals.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return ordered
        .map(
          (currency) =>
              '${currency.key} ${currency.value.toStringAsFixed(currency.key == 'KHR' ? 0 : 2)}',
        )
        .join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final active = listings?.where((item) => item['status'] == 'ACTIVE');
    final pending = orders?.where(
      (order) => const {
        'REQUESTED',
        'ACCEPTED',
        'AWAITING_PAYMENT',
      }.contains(order['status']),
    );
    final recent = sales?['recentTransactions'];
    final transactions = recent is List ? recent.whereType<Map>() : null;
    final hasError = sales == null || listings == null || orders == null;

    return RefreshIndicator(
      onRefresh: load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        children: [
          KaksekarHeading(
            widget.salesOnly
                ? context.tr('Sales overview')
                : widget.displayName == null
                ? context.tr('Farmer dashboard')
                : context.tr('Welcome, {name}', {'name': widget.displayName!}),
            context.tr(
              widget.salesOnly
                  ? 'Sales and payments by currency.'
                  : 'Your farm at a glance.',
            ),
          ),
          const SizedBox(height: 12),
          if (!widget.salesOnly) ...[
            KaksekarMarketBanner(farmer: true, onExplore: widget.onOrders),
            const SizedBox(height: 12),
          ],
          DashboardMetrics(
            metrics: [
              (
                label: context.tr('Verified TEST sales'),
                value: _amounts(
                  orders,
                  (order) => order['paymentStatus'] == 'VERIFIED',
                  sales?['verifiedSales'],
                ),
                detail: null,
              ),
              (
                label: context.tr('Outstanding TEST payments'),
                value: _amounts(
                  orders,
                  (order) => order['status'] == 'AWAITING_PAYMENT',
                  sales?['outstandingPayments'],
                ),
                detail: null,
              ),
              (
                label: context.tr('Completed orders'),
                value: '${sales?['completedOrders'] ?? '—'}',
                detail: null,
              ),
              (
                label: context.tr('Active listings'),
                value: '${active?.length ?? '—'}',
                detail: pending == null
                    ? null
                    : context.tr('Pending requests: {count}', {
                        'count': pending.length,
                      }),
              ),
            ],
          ),
          if (widget.onSales case final salesAction?
              when !widget.salesOnly) ...[
            const SizedBox(height: 12),
            RoleChoices(
              items: [
                (
                  label: context.tr('Manage listings'),
                  selected: true,
                  onTap: widget.onListings,
                ),
                (
                  label: context.tr('View orders'),
                  selected: false,
                  onTap: widget.onOrders,
                ),
                (
                  label: context.tr('View sales'),
                  selected: false,
                  onTap: salesAction,
                ),
              ],
            ),
          ],
          if (busy) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
          ],
          if (!busy && hasError)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Card(
                color: const Color(0xfffef7e6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: Color(0xfff3dfa9)),
                ),
                child: ListTile(
                  leading: const Icon(
                    Icons.cloud_off_outlined,
                    color: Color(0xff92400e),
                  ),
                  title: Text(
                    context.tr('Some dashboard data could not be loaded.'),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  trailing: TextButton(
                    onPressed: load,
                    child: Text(context.tr('Retry')),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 22),
          if (widget.onSales == null)
            _section('Needs attention', 'View orders', widget.onOrders)
          else
            TitleRow(text: context.tr('Needs attention')),
          const SizedBox(height: 10),
          if (pending != null)
            Card(
              child: Column(
                children: [
                  if (pending.isEmpty)
                    ListTile(
                      leading: const Icon(Icons.check_circle_outline_rounded),
                      title: Text(context.tr('No orders need attention.')),
                    ),
                  for (var i = 0; i < pending.take(4).length; i++) ...[
                    _orderRow(
                      pending.elementAt(i),
                      pending.elementAt(i)['id'] ??
                          pending.elementAt(i)['orderId'],
                    ),
                    if (i < pending.take(4).length - 1)
                      const Divider(height: 1, indent: 16),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 22),
          _section('Stock', 'View listings', widget.onListings),
          const SizedBox(height: 10),
          if (active != null)
            Card(
              child: Column(
                children: [
                  if (active.isEmpty)
                    ListTile(
                      leading: const Icon(Icons.eco_outlined),
                      title: Text(context.tr('No listings available.')),
                    ),
                  for (var i = 0; i < active.take(4).length; i++) ...[
                    ListTile(
                      onTap: widget.onListings,
                      leading: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.eco_outlined,
                          size: 19,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      title: Text(
                        "${active.elementAt(i)['title'] ?? context.tr('Listing')}",
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        context.tr('Stock: {quantity}', {
                          'quantity':
                              "${active.elementAt(i)['availableQty'] ?? '—'} ${active.elementAt(i)['unit'] ?? ''}"
                                  .trim(),
                        }),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                    ),
                    if (i < active.take(4).length - 1)
                      const Divider(height: 1, indent: 66),
                  ],
                ],
              ),
            ),
          if (transactions != null) ...[
            const SizedBox(height: 22),
            TitleRow(text: context.tr('Recent orders')),
            const SizedBox(height: 10),
            Card(
              child: Column(
                children: [
                  if (transactions.isEmpty)
                    ListTile(
                      leading: const Icon(Icons.receipt_long_outlined),
                      title: Text(context.tr('No orders yet.')),
                    ),
                  for (var i = 0; i < transactions.take(5).length; i++) ...[
                    _orderRow(
                      transactions.elementAt(i),
                      transactions.elementAt(i)['orderId'],
                    ),
                    if (i < transactions.take(5).length - 1)
                      const Divider(height: 1, indent: 16),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _section(String title, String action, VoidCallback onPressed) => Row(
    children: [
      Expanded(child: TitleRow(text: context.tr(title))),
      TextButton(onPressed: onPressed, child: Text(context.tr(action))),
    ],
  );

  Widget _orderRow(Map order, Object? id) {
    final theme = Theme.of(context);
    final amount = order['amount'] ?? order['finalTotal'];
    final statusCode = "${order['status'] ?? ''}";
    return ListTile(
      onTap: widget.onOrders,
      title: Text(
        context.tr('Order {id}', {'id': id ?? '—'}),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleSmall,
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: KaksekarStatusLabel(
            context.statusLabel(statusCode),
            tone: kaksekarToneForStatus(statusCode),
            compact: true,
          ),
        ),
      ),
      trailing: amount == null
          ? Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            )
          : Text(
              "$amount ${order['currency'] ?? ''}".trim(),
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
    );
  }
}
