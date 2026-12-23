import 'test_payment_views.dart';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/l10n/farm_language.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/repositories/payment_dashboard_repository.dart';
import '../../shared/widgets/kaksekar_brand.dart';
import '../../shared/widgets/role_widgets.dart';

class LiveOrdersPage extends StatefulWidget {
  const LiveOrdersPage({
    super.key,
    required this.orders,
    required this.payments,
    required this.issues,
    required this.farmer,
    this.active = true,
    this.onAcceptedCount,
  });
  final OrderRepository orders;
  final PaymentRepository payments;
  final IssueRepository issues;
  final bool farmer;
  final bool active;
  final ValueChanged<int>? onAcceptedCount;
  @override
  State<LiveOrdersPage> createState() => _LiveOrdersPageState();
}

class _LiveOrdersPageState extends State<LiveOrdersPage> {
  String? _filter;
  bool loading = true;
  int _loadVersion = 0;
  String? error;
  List<Map<String, dynamic>> rows = [];
  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void didUpdateWidget(covariant LiveOrdersPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active && !loading) load();
  }

  Future<void> load() async {
    if (!mounted) return;
    final version = ++_loadVersion;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final data = (await widget.orders.list()).data;
      final list = data is List
          ? data
          : data is Map
          ? (data['content'] ?? data['items'] ?? data['data'] ?? [])
          : [];
      if (list is! List) throw const FormatException();
      if (mounted && version == _loadVersion) {
        setState(
          () => rows = list
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList(),
        );
        widget.onAcceptedCount?.call(
          rows.where((order) => status(order) == 'ACCEPTED').length,
        );
      }
    } catch (_) {
      if (mounted && version == _loadVersion) {
        setState(() => error = 'Could not load orders.');
      }
    } finally {
      if (mounted && version == _loadVersion) {
        setState(() => loading = false);
      }
    }
  }

  String value(Map x, List<String> keys, [String fallback = '—']) =>
      (keys
              .map((k) => x[k])
              .firstWhere((v) => v != null, orElse: () => fallback))
          .toString();
  String id(Map x) => value(x, ['id', 'orderId'], '');
  String status(Map x) => value(x, ['status', 'orderStatus'], '').toUpperCase();

  @override
  Widget build(BuildContext context) {
    final visible = rows.where(
      (order) =>
          _filter == null ||
          status(order) == _filter ||
          (_filter == 'DELIVERED' && status(order) == 'AWAITING_PAYMENT'),
    );
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: RefreshIndicator(
        onRefresh: load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            KaksekarHeading(
              context.tr(widget.farmer ? 'Incoming orders' : 'My orders'),
              context.tr(
                widget.farmer
                    ? 'Respond to buyer requests and track deliveries.'
                    : 'Follow requests, deliveries and payments.',
              ),
            ),
            const SizedBox(height: 14),
            RoleChoices(
              scrollable: true,
              items: [
                for (final filter in <String?>[
                  null,
                  'REQUESTED',
                  'ACCEPTED',
                  'DELIVERED',
                  'COMPLETED',
                  'DECLINED',
                  'CANCELLED',
                ])
                  (
                    label: filter == null
                        ? context.tr('All')
                        : context.statusLabel(filter),
                    selected: _filter == filter,
                    onTap: () => setState(() => _filter = filter),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (error case final message?)
              KaksekarEmptyState(
                icon: Icons.cloud_off_outlined,
                title: context.tr(message),
                action: OutlinedButton(
                  onPressed: load,
                  child: Text(context.tr('Retry')),
                ),
              )
            else if (visible.isEmpty)
              KaksekarEmptyState(
                icon: Icons.receipt_long_outlined,
                title: context.tr('No orders yet.'),
              )
            else
              for (final order in visible)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _orderCard(order),
                ),
          ],
        ),
      ),
    );
  }

  Widget _orderCard(Map<String, dynamic> o) {
    final item = o['item'] is Map
        ? Map<String, dynamic>.from(o['item'] as Map)
        : <String, dynamic>{};
    final requested = item['requestedQty'] ?? o['requestedQty'];
    final delivered = item['deliveredQty'] ?? o['deliveredQty'];
    final total = o['finalTotal'];
    final paymentStatus = o['paymentStatus'];
    final theme = Theme.of(context);
    final currentStatus = status(o);
    final code = context.tr('Order {id}', {'id': id(o)});
    final title = item['productTitle'] ?? o['productTitle'];
    final hasTitle = title is String && title.isNotEmpty;
    return Card(
      child: InkWell(
        onTap: () => _showOrder(o),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Flexible(
                    child: KaksekarStatusLabel(
                      context.statusLabel(currentStatus),
                      tone: kaksekarToneForStatus(currentStatus),
                      compact: true,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hasTitle ? title : code,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          [
                            if (hasTitle) code,
                            context.tr('Requested: {quantity}', {
                              'quantity': requested ?? '—',
                            }),
                          ].join(' · '),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  if (total != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      '$total ${value(o, ['currency'], '')}'.trim(),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
              if ((delivered != null && currentStatus != 'ACCEPTED') ||
                  paymentStatus != null) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(height: 1),
                ),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (delivered != null && currentStatus != 'ACCEPTED')
                      Text(
                        context.tr('Delivered: {quantity}', {
                          'quantity': delivered,
                        }),
                        style: theme.textTheme.bodySmall,
                      ),
                    if (paymentStatus != null)
                      KaksekarStatusLabel(
                        context.tr('TEST payment: {status}', {
                          'status': context.statusLabel('$paymentStatus'),
                        }),
                        tone: kaksekarToneForStatus('$paymentStatus'),
                        compact: true,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showOrder(Map<String, dynamic> order) {
    final orderId = id(order);
    var busy = false;
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => StatefulBuilder(
          builder: (detailContext, setDetailState) {
            final theme = Theme.of(detailContext);
            final currentStatus = status(order);
            final paymentStatus = order['paymentStatus'];
            final item = order['item'] is Map ? order['item'] as Map : order;
            final requested = item['requestedQty'] ?? order['requestedQty'];
            final delivered = item['deliveredQty'] ?? order['deliveredQty'];
            final total = order['finalTotal'];
            final currency = value(order, ['currency'], '');
            final accepted = currentStatus == 'ACCEPTED';
            final deliveryComplete = [
              'DELIVERED',
              'AWAITING_PAYMENT',
              'COMPLETED',
            ].contains(currentStatus);
            final verified =
                paymentStatus == 'VERIFIED' || currentStatus == 'COMPLETED';

            Future<void> run(Future<void> Function() action) async {
              setDetailState(() => busy = true);
              try {
                await action();
              } finally {
                if (detailContext.mounted) {
                  setDetailState(() {
                    busy = false;
                    for (final row in rows) {
                      if (id(row) == orderId) {
                        order = row;
                        break;
                      }
                    }
                  });
                }
              }
            }

            final steps = [
              ('Requested', true),
              if (!['CANCELLED', 'DECLINED'].contains(currentStatus)) ...[
                ('Accepted', accepted || deliveryComplete),
                ('Delivery confirmed by both parties', deliveryComplete),
                ('TEST payment verified', verified),
                ('Completed', currentStatus == 'COMPLETED'),
              ] else
                (detailContext.statusLabel(currentStatus), true),
            ];
            final amountRows = [
              ('Requested quantity', '${requested ?? '—'}', false),
              if (deliveryComplete)
                ('Delivered quantity', '${delivered ?? '—'}', false),
              if (total != null)
                ('Final total', '$total $currency'.trim(), true),
            ];

            return Scaffold(
              appBar: AppBar(
                centerTitle: false,
                title: Text(detailContext.tr('Order details')),
                actions: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 16),
                    child: Center(
                      child: KaksekarStatusLabel(
                        detailContext.statusLabel(currentStatus),
                        tone: kaksekarToneForStatus(currentStatus),
                        compact: true,
                      ),
                    ),
                  ),
                ],
              ),
              body: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 580),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.receipt_long_outlined,
                                  size: 20,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SelectableText(
                                      orderId,
                                      style: theme.textTheme.titleSmall,
                                    ),
                                    if (paymentStatus != null) ...[
                                      const SizedBox(height: 6),
                                      KaksekarStatusLabel(
                                        detailContext.tr(
                                          'TEST payment: {status}',
                                          {
                                            'status': detailContext.statusLabel(
                                              '$paymentStatus',
                                            ),
                                          },
                                        ),
                                        tone: kaksekarToneForStatus(
                                          '$paymentStatus',
                                        ),
                                        compact: true,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (accepted) ...[
                        const SizedBox(height: 14),
                        KaksekarCover(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                detailContext.tr('Review delivered quantity'),
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: KaksekarCover.foreground,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${delivered ?? requested ?? '—'}',
                                style: theme.textTheme.headlineLarge?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 14),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: KaksekarCover.background,
                                ),
                                onPressed: busy
                                    ? null
                                    : () =>
                                          run(() => _delivery(orderId, order)),
                                child: Text(
                                  detailContext.tr('Confirm delivery'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      Text(
                        detailContext.tr('Amount'),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Card(
                        child: Column(
                          children: [
                            for (var i = 0; i < amountRows.length; i++) ...[
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        detailContext.tr(amountRows[i].$1),
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                    ),
                                    Text(
                                      amountRows[i].$2,
                                      style:
                                          (amountRows[i].$3
                                                  ? theme.textTheme.titleLarge
                                                  : theme.textTheme.titleSmall)
                                              ?.copyWith(
                                                color: amountRows[i].$3
                                                    ? theme.colorScheme.primary
                                                    : theme
                                                          .colorScheme
                                                          .onSurface,
                                                fontWeight: FontWeight.w700,
                                              ),
                                    ),
                                  ],
                                ),
                              ),
                              if (i < amountRows.length - 1)
                                const Divider(height: 1),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        detailContext.tr('Progress'),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              for (var i = 0; i < steps.length; i++)
                                IntrinsicHeight(
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      SizedBox(
                                        width: 24,
                                        child: Column(
                                          children: [
                                            Icon(
                                              steps[i].$2
                                                  ? Icons.check_circle_rounded
                                                  : Icons
                                                        .radio_button_unchecked_rounded,
                                              size: 20,
                                              color: steps[i].$2
                                                  ? theme.colorScheme.primary
                                                  : theme
                                                        .colorScheme
                                                        .outlineVariant,
                                            ),
                                            if (i < steps.length - 1)
                                              Expanded(
                                                child: Container(
                                                  width: 2,
                                                  margin:
                                                      const EdgeInsets.symmetric(
                                                        vertical: 3,
                                                      ),
                                                  color: steps[i + 1].$2
                                                      ? theme
                                                            .colorScheme
                                                            .primary
                                                            .withValues(
                                                              alpha: 0.45,
                                                            )
                                                      : theme
                                                            .colorScheme
                                                            .outlineVariant,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Padding(
                                          padding: EdgeInsets.only(
                                            bottom: i < steps.length - 1
                                                ? 14
                                                : 0,
                                          ),
                                          child: Text(
                                            detailContext.tr(steps[i].$1),
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(
                                                  color: steps[i].$2
                                                      ? theme
                                                            .colorScheme
                                                            .onSurface
                                                      : theme
                                                            .colorScheme
                                                            .onSurfaceVariant,
                                                  fontWeight: steps[i].$2
                                                      ? FontWeight.w600
                                                      : FontWeight.w400,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      if (widget.farmer && currentStatus == 'REQUESTED') ...[
                        FilledButton(
                          onPressed: busy
                              ? null
                              : () => run(
                                  () =>
                                      act(() => widget.orders.accept(orderId)),
                                ),
                          child: Text(detailContext.tr('Accept')),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton(
                          onPressed: busy
                              ? null
                              : () => run(() async {
                                  final confirmed = await showDialog<bool>(
                                    context: detailContext,
                                    builder: (c) => AlertDialog(
                                      title: Text(
                                        c.tr('Decline this request?'),
                                      ),
                                      content: Text(orderId),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(c),
                                          child: Text(c.tr('Back')),
                                        ),
                                        FilledButton(
                                          style: FilledButton.styleFrom(
                                            backgroundColor: Theme.of(c)
                                                .colorScheme
                                                .error,
                                          ),
                                          onPressed: () =>
                                              Navigator.pop(c, true),
                                          child: Text(c.tr('Decline')),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirmed == true && mounted) {
                                    await act(
                                      () => widget.orders.decline(orderId),
                                    );
                                  }
                                }),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: theme.colorScheme.error,
                            side: BorderSide(
                              color: theme.colorScheme.error.withValues(
                                alpha: 0.35,
                              ),
                            ),
                          ),
                          child: Text(detailContext.tr('Decline')),
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (!widget.farmer &&
                          currentStatus == 'AWAITING_PAYMENT' &&
                          (paymentStatus == null ||
                              paymentStatus == 'PENDING')) ...[
                        FilledButton(
                          onPressed: busy
                              ? null
                              : () => run(() => _payment(orderId)),
                          child: Text(
                            detailContext.tr('TEST payment instructions'),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (paymentStatus == 'VERIFIED' && total != null) ...[
                        OutlinedButton.icon(
                          onPressed: () =>
                              showTestReceipt(detailContext, orderId, {
                                if (item['productTitle'] != null)
                                  'Listing': item['productTitle'].toString(),
                                if (delivered != null)
                                  'Confirmed quantity': '$delivered',
                                'Final total': '$currency $total',
                                if (order['paymentReference'] != null)
                                  'Reference': order['paymentReference']
                                      .toString(),
                              }),
                          icon: const Icon(Icons.receipt_outlined, size: 18),
                          label: Text(
                            detailContext.tr('TEST transaction receipt'),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (!widget.farmer &&
                          (currentStatus == 'REQUESTED' || accepted)) ...[
                        OutlinedButton(
                          onPressed: busy
                              ? null
                              : () => run(() => _cancel(orderId)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: theme.colorScheme.error,
                            side: BorderSide(
                              color: theme.colorScheme.error.withValues(
                                alpha: 0.35,
                              ),
                            ),
                          ),
                          child: Text(detailContext.tr('Cancel')),
                        ),
                        const SizedBox(height: 10),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: busy ? null : () => _history(orderId),
                              icon: const Icon(Icons.history_rounded, size: 18),
                              label: Text(detailContext.tr('History')),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: busy
                                  ? null
                                  : () => run(() => _report(orderId)),
                              icon: const Icon(Icons.flag_outlined, size: 18),
                              label: Text(detailContext.tr('Report issue')),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> act(Future<dynamic> Function() action) async {
    try {
      await action();
      await load();
    } on DioException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr('Action failed ({reason}).', {
                'reason': e.response?.statusCode ?? context.tr('network error'),
              }),
            ),
          ),
        );
      }
    }
  }

  Future<void> _cancel(String order) async {
    final reason = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(context.tr('Cancel order')),
        content: TextField(
          controller: reason,
          decoration: InputDecoration(
            labelText: context.tr('Reason (optional)'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(context.tr('Back')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(context.tr('Cancel order')),
          ),
        ],
      ),
    );
    if (ok == true) {
      await act(() => widget.orders.cancel(order, reason: reason.text));
    }
    reason.dispose();
  }

  Future<void> _delivery(String order, Map o) async {
    final item = o['item'] is Map
        ? Map<String, dynamic>.from(o['item'] as Map)
        : <String, dynamic>{};
    final initial =
        item['deliveredQty'] ??
        o['deliveredQty'] ??
        item['requestedQty'] ??
        o['requestedQty'] ??
        1;
    final qty = TextEditingController(text: '$initial');
    final v = await showDialog<double>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(context.tr('Confirm delivery')),
        content: TextField(
          controller: qty,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: context.tr('Delivered quantity'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(context.tr('Back')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, double.tryParse(qty.text)),
            child: Text(context.tr('Confirm')),
          ),
        ],
      ),
    );
    qty.dispose();
    if (v != null) {
      await act(() => widget.orders.confirmDelivery(order, v, true));
    }
  }

  Future<void> _payment(String order) async {
    try {
      final r = await widget.payments.instructions(order);
      if (!mounted) return;
      final payload = r.data;
      if (payload is! Map || payload['testOnly'] != true) {
        throw const FormatException('Expected TEST payment instructions');
      }
      final currency = payload['currency'];
      final reference = payload['reference'];
      final amount = double.tryParse('${payload['amount']}');
      if (currency is! String ||
          currency.trim().isEmpty ||
          reference is! String ||
          reference.trim().isEmpty ||
          amount == null ||
          !amount.isFinite ||
          amount <= 0) {
        throw const FormatException('Incomplete TEST payment instructions');
      }
      final report = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (context) {
            final theme = Theme.of(context);
            return Scaffold(
              appBar: AppBar(),
              body: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 580),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    children: [
                      KaksekarHeading(
                        context.tr('KHQR TEST payment'),
                        context.tr('Order {id}', {'id': order}),
                      ),
                      const SizedBox(height: 14),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: KaksekarStatusLabel(
                          context.tr('TEST ONLY · NON-PAYABLE'),
                          tone: KaksekarTone.warning,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              SvgPicture.asset('assets/figma/test-payment.svg'),
                              const SizedBox(height: 12),
                              Text(
                                context.tr('SIMULATED QR · DO NOT SCAN'),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Card(
                        child: Column(
                          children: [
                            ListTile(
                              title: Text(context.tr('Final payable amount')),
                              trailing: Text(
                                "$currency ${payload['amount']}",
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const Divider(height: 1),
                            ListTile(
                              title: Text(context.tr('Reference')),
                              subtitle: SelectableText(
                                reference,
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      KaksekarNoticeCard(
                        icon: Icons.science_outlined,
                        body: context.tr(
                          'Report the simulated transaction using the test reference.',
                        ),
                        tone: KaksekarTone.warning,
                      ),
                    ],
                  ),
                ),
              ),
              bottomNavigationBar: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  border: Border(
                    top: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                ),
                child: SafeArea(
                  minimum: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                  child: Align(
                    alignment: Alignment.topCenter,
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 540),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: Text(context.tr('Report TEST payment')),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
      if (report == true && mounted) {
        await _paymentReport(order, reference, amount, currency);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Could not load payment instructions.')),
          ),
        );
      }
    }
  }

  Future<void> _paymentReport(
    String order,
    String reference,
    double amount,
    String currency,
  ) async {
    final result = await collectTestReport(
      context,
      order,
      reference,
      amount,
      currency,
    );
    if (result != null && mounted) {
      await act(
        () => widget.payments.report(order, result.$1, result.$2, currency),
      );
    }
  }

  Future<void> _history(String order) async {
    try {
      final response = await widget.orders.history(order);
      final entries = response.data;
      if (entries is! List) throw const FormatException();
      if (mounted) {
        showDialog<void>(
          context: context,
          builder: (c) => AlertDialog(
            title: Text(context.tr('Order history')),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (entries.isEmpty) Text(c.tr('No order history yet.')),
                  for (final entry in entries.whereType<Map>())
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        [
                          [
                            if (entry['previousStatus']
                                case final String previous)
                              c.statusLabel(previous),
                            c.statusLabel('${entry['status'] ?? ''}'),
                          ].join(' → '),
                          if (DateTime.tryParse('${entry['changedAt']}')
                              case final DateTime date)
                            MaterialLocalizations.of(c)
                                .formatMediumDate(date.toLocal()),
                          if (entry['changedBy'] case final String actor) actor,
                          if (entry['reason'] case final String reason) reason,
                        ].join('\n'),
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c),
                child: Text(context.tr('Close')),
              ),
            ],
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Could not load order history.'))),
        );
      }
    }
  }

  Future<void> _report(String order) async {
    final reason = TextEditingController();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(context.tr('Report an issue')),
        content: TextField(
          controller: reason,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: context.tr('Describe the issue'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(context.tr('Back')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(context.tr('Send report')),
          ),
        ],
      ),
    );
    if (submitted == true && reason.text.trim().isNotEmpty) {
      await act(() => widget.issues.create(reason.text.trim(), orderId: order));
    }
    reason.dispose();
  }
}
