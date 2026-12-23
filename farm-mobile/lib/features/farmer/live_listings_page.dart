import 'package:flutter/material.dart';

import '../../shared/widgets/produce_review.dart';

import '../../core/l10n/farm_language.dart';
import '../../data/repositories/marketplace_repository.dart';
import '../../shared/widgets/kaksekar_brand.dart';
import '../../shared/widgets/role_widgets.dart';
import '../../shared/widgets/entry_widgets.dart';

enum _ListingAction { edit, close }

class LiveListingsPage extends StatefulWidget {
  const LiveListingsPage({super.key, required this.marketplace});
  final MarketplaceRepository marketplace;
  @override
  State<LiveListingsPage> createState() => _LiveListingsPageState();
}

class _LiveListingsPageState extends State<LiveListingsPage> {
  String? _filter;
  bool busy = true;
  String? error;
  List<Map<String, dynamic>> listings = [];
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final d = (await widget.marketplace.mine()).data;
      final a = d is List
          ? d
          : d is Map
          ? (d['content'] ?? d['items'] ?? [])
          : [];
      if (a is! List) throw const FormatException();
      if (mounted) {
        setState(
          () => listings = a
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList(),
        );
      }
    } catch (_) {
      if (mounted) setState(() => error = 'Could not load your listings.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = listings.where((listing) {
      final status = '${listing['status']}'.toUpperCase();
      final stock = double.tryParse(
        '${listing['availableQty'] ?? listing['quantity']}',
      );
      return switch (_filter) {
        'ACTIVE' => status == 'ACTIVE' && (stock == null || stock > 0),
        'OUT_OF_STOCK' =>
          status == 'OUT_OF_STOCK' || (status == 'ACTIVE' && stock == 0),
        'CLOSED' => status == 'CLOSED',
        _ => true,
      };
    }).toList();
    final theme = Theme.of(context);
    return Scaffold(
      bottomNavigationBar: busy || error != null
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                border: Border(
                  top: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
              ),
              child: SafeArea(
                top: false,
                bottom: false,
                minimum: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: _addButton(context),
              ),
            ),
      body: RefreshIndicator(
        onRefresh: load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              sliver: SliverToBoxAdapter(
                child: KaksekarHeading(
                  context.tr('My produce'),
                  context.tr('Manage the produce you sell on Kaksekar.'),
                ),
              ),
            ),
            if (listings.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      RoleChoices(
                        items: [
                          for (final (value, label) in <(String?, String)>[
                            (null, 'All'),
                            ('ACTIVE', 'Active'),
                            ('OUT_OF_STOCK', 'Out of stock'),
                          ])
                            (
                              label: context.tr(label),
                              selected: _filter == value,
                              onTap: () => setState(() => _filter = value),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      EntryOption(
                        icon: Icons.archive_outlined,
                        selected: _filter == 'CLOSED',
                        title: context.tr('Closed listings'),
                        subtitle: context.tr('Past harvests'),
                        onTap: () => setState(
                          () => _filter = _filter == 'CLOSED' ? null : 'CLOSED',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (busy)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (error case final message?)
              SliverToBoxAdapter(
                child: _ListingsNotice(
                  icon: Icons.cloud_off_outlined,
                  title: context.tr(message),
                  action: OutlinedButton(
                    onPressed: load,
                    child: Text(context.tr('Retry')),
                  ),
                ),
              )
            else if (visible.isEmpty)
              SliverToBoxAdapter(
                child: _ListingsNotice(
                  icon: Icons.eco_outlined,
                  title: context.tr(
                    listings.isEmpty ? 'No listings yet' : 'No listings found.',
                  ),
                  detail: context.tr(
                    'Add your first product so buyers can find it.',
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                sliver: SliverList.builder(
                  itemCount: visible.length,
                  itemBuilder: (context, index) => _listingCard(visible[index]),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _addButton(BuildContext context) => FilledButton.icon(
    onPressed: _edit,
    icon: const Icon(Icons.add),
    label: Text(context.tr('Add listing')),
  );

  Widget _listingCard(Map<String, dynamic> listing) {
    final theme = Theme.of(context);
    final id = '${listing['id'] ?? listing['listingId'] ?? ''}';
    final status = '${listing['status'] ?? ''}';
    final price = "${listing['price'] ?? '—'} ${listing['currency'] ?? ''}"
        .trim();
    final stock =
        "${listing['availableQty'] ?? listing['quantity'] ?? '—'} ${listing['unit'] ?? ''}"
            .trim();
    final image = listing['imageUrl'] ?? listing['thumbnailUrl'];
    final placeholder = ColoredBox(
      color: theme.colorScheme.primaryContainer,
      child: Icon(Icons.eco_outlined, color: theme.colorScheme.primary),
    );
    final titleText =
        '${listing['title'] ?? listing['name'] ?? context.tr('Listing')}';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        minTileHeight: 72,
        contentPadding: const EdgeInsetsDirectional.fromSTEB(12, 8, 6, 8),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox.square(
            dimension: 52,
            child: image is String && image.isNotEmpty
                ? Image.network(
                    image,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => placeholder,
                  )
                : placeholder,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                titleText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
            ),
            if (status.isNotEmpty) ...[
              const SizedBox(width: 6),
              KaksekarStatusLabel(
                context.statusLabel(status),
                tone: kaksekarToneForStatus(status),
                compact: true,
              ),
            ],
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            [
              if (listing['category'] case final String category
                  when category.isNotEmpty)
                context.tr(category),
              price,
              stock,
            ].join(' · '),
            style: theme.textTheme.bodySmall,
          ),
        ),
        trailing: id.isEmpty
            ? null
            : IconButton(
                tooltip: context.tr('Listing actions'),
                icon: Icon(
                  Icons.more_horiz_rounded,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                onPressed: () => _showListingActions(listing, id),
              ),
        onTap: id.isEmpty ? null : () => _showListingActions(listing, id),
      ),
    );
  }

  Future<void> _showListingActions(
    Map<String, dynamic> listing,
    String id,
  ) async {
    final action = await showModalBottomSheet<_ListingAction>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 480),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: Text(sheetContext.tr('Edit listing')),
                onTap: () => Navigator.pop(sheetContext, _ListingAction.edit),
              ),
              ListTile(
                leading: const Icon(Icons.archive_outlined),
                title: Text(sheetContext.tr('Close listing')),
                onTap: () => Navigator.pop(sheetContext, _ListingAction.close),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || action == null) return;
    if (action == _ListingAction.edit) {
      await _edit(initial: listing, id: id);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.tr('Close listing?')),
        content: Text(
          dialogContext.tr('Buyers will no longer see this listing.'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(dialogContext.tr('Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(dialogContext.tr('Close listing')),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) await _close(id);
  }

  Future<void> _edit({Map<String, dynamic>? initial, String? id}) async {
    final result = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(builder: (_) => ListingEditor(initial: initial)),
    );
    if (result == null || !mounted) return;
    try {
      if (id == null) {
        await widget.marketplace.create(result);
      } else {
        await widget.marketplace.update(id, result);
      }
      if (mounted) await load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Could not save listing.'))),
        );
      }
    }
  }

  Future<void> _close(String id) async {
    try {
      await widget.marketplace.close(id);
      if (mounted) await load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Could not close listing.'))),
        );
      }
    }
  }
}

class _ListingsNotice extends StatelessWidget {
  const _ListingsNotice({
    required this.icon,
    required this.title,
    this.action,
    this.detail,
  });

  final IconData icon;
  final String title;
  final String? detail;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundColor: theme.colorScheme.primary,
                child: Icon(icon, size: 28),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              if (detail case final message?) ...[
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (action case final button?) ...[
                const SizedBox(height: 20),
                button,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class ListingEditor extends StatefulWidget {
  const ListingEditor({super.key, required this.initial, this.demo = false});
  final bool demo;

  final Map<String, dynamic>? initial;

  @override
  State<ListingEditor> createState() => _ListingEditorState();
}

class _ListingEditorState extends State<ListingEditor> {
  final _form = GlobalKey<FormState>();
  late var _title =
      "${widget.initial?['title'] ?? widget.initial?['name'] ?? ''}";
  late var _quantity =
      "${widget.initial?['availableQty'] ?? widget.initial?['quantity'] ?? ''}";
  late var _price = "${widget.initial?['price'] ?? ''}";
  late var _currency = "${widget.initial?['currency'] ?? 'USD'}";

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final creating = widget.initial == null;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr(creating ? 'Create listing' : 'Edit listing')),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                Text(
                  context.tr('Product details'),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextFormField(
                      initialValue: _title,
                      maxLength: 200,
                      decoration: InputDecoration(
                        labelText: context.tr('Product title'),
                        prefixIcon: const Icon(Icons.eco_outlined),
                        counterText: '',
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? context.tr('Enter a name')
                          : null,
                      onSaved: (value) => _title = value!.trim(),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  context.tr('Price and stock'),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (creating && !widget.demo) ...[
                          Wrap(
                            spacing: 8,
                            children: [
                              for (final currency in const ['USD', 'KHR'])
                                ChoiceChip(
                                  label: Text(currency),
                                  selected: currency == _currency,
                                  onSelected: (_) =>
                                      setState(() => _currency = currency),
                                ),
                            ],
                          ),
                          const SizedBox(height: 14),
                        ],
                        _numberField(
                          'Price ({currency})',
                          _price,
                          (value) => _price = value,
                        ),
                        const SizedBox(height: 12),
                        _numberField(
                          'Available quantity',
                          _quantity,
                          (value) => _quantity = value,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () async {
                    final form = _form.currentState!;
                    if (!form.validate()) return;
                    form.save();
                    final approved = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProduceReview(
                          title: _title,
                          price: '$_currency $_price',
                          quantity: _quantity,
                          editing: !creating,
                        ),
                      ),
                    );
                    if (!context.mounted || approved != true) return;
                    Navigator.pop(context, {
                      'title': _title,
                      'availableQty': double.parse(_quantity),
                      'price': double.parse(_price),
                      'currency': _currency,
                    });
                  },
                  child: Text(context.tr('Preview listing')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _numberField(
    String label,
    String initial,
    ValueChanged<String> save,
  ) => TextFormField(
    initialValue: initial,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(
      labelText: context.tr(label, {'currency': _currency}),
    ),
    validator: (value) {
      final number = double.tryParse(value?.trim() ?? '');
      return number == null || !number.isFinite || number < 0.01
          ? context.tr('Enter a number of at least 0.01.')
          : null;
    },
    onSaved: (value) => save(value!.trim()),
  );
}
