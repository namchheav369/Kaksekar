import 'produce_filters.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../core/demo/demo_store.dart';
import '../../shared/widgets/product_card.dart';
import '../../shared/widgets/kaksekar_brand.dart';
import '../../shared/widgets/role_widgets.dart';

class MarketplacePage extends StatefulWidget {
  const MarketplacePage({super.key, required this.store, this.onExplore});
  final DemoStore store;
  final VoidCallback? onExplore;
  @override
  State<MarketplacePage> createState() => _MarketplacePageState();
}

class _MarketplacePageState extends State<MarketplacePage> {
  final _search = TextEditingController();
  String query = '';
  String? category;
  ProduceFilters filters = const ProduceFilters();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> openFilters() async {
    final selected = await showModalBottomSheet<ProduceFilters>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 520),
      builder: (_) => ProduceFilterSheet(initial: filters),
    );
    if (mounted && selected != null) setState(() => filters = selected);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, child) {
        final explore = widget.onExplore;
        final products = widget.store
            .search(query.trim(), display: context.demoText)
            .where(
              (product) => category == null || product.category == category,
            )
            .where(
              (p) =>
                  p.price >= (filters.minPrice ?? 0) &&
                  p.price <= (filters.maxPrice ?? double.infinity) &&
                  p.stock >= (filters.minQty ?? 0) &&
                  (!filters.availableOnly || p.stock > 0),
            )
            .toList();
        if (filters.sort == 'price') {
          products.sort((a, b) => b.price.compareTo(a.price));
        }
        if (filters.sort == 'asc') {
          final reversed = products.reversed.toList();
          products.setAll(0, reversed);
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            KaksekarHeading(
              context.tr(
                widget.onExplore == null
                    ? 'Explore produce'
                    : 'Fresh from local farms',
              ),
              context.tr(
                widget.onExplore == null
                    ? 'Find fresh produce near you.'
                    : 'Shop seasonal Cambodian produce.',
              ),
            ),
            const SizedBox(height: 16),
            if (explore == null)
              TextField(
                controller: _search,
                onChanged: (v) => setState(() => query = v),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  prefixIcon: Icon(
                    CupertinoIcons.search,
                    size: 20,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (query.isNotEmpty)
                        IconButton(
                          tooltip: context.tr('Close'),
                          onPressed: () {
                            _search.clear();
                            setState(() => query = '');
                          },
                          icon: const Icon(Icons.close_rounded, size: 18),
                        ),
                      IconButton(
                        tooltip: context.tr('Filter produce'),
                        onPressed: openFilters,
                        icon: Badge(
                          isLabelVisible: filters.hasActive,
                          backgroundColor: theme.colorScheme.primary,
                          child: Icon(
                            Icons.tune_rounded,
                            color: filters.hasActive
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  hintText: context.tr('Search fresh produce'),
                ),
              )
            else ...[
              ProduceSearchTile(
                title: context.tr('Search fresh produce'),
                detail: context.tr('Tomatoes, greens, mangoes…'),
                onTap: explore,
              ),
              const SizedBox(height: 14),
              KaksekarMarketBanner(onExplore: explore),
              const SizedBox(height: 18),
              RoleSectionHeading(
                context.tr('Shop by category'),
                action: context.tr('View all'),
                onTap: explore,
              ),
            ],
            const SizedBox(height: 12),
            RoleChoices(
              items: [
                for (final value in <String?>[
                  if (explore == null) null,
                  'Vegetables',
                  'Fruit',
                  'Rice',
                ])
                  (
                    label: context.tr(value ?? 'All produce'),
                    selected: value == category,
                    onTap: () => setState(
                      () => category = category == value ? null : value,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            RoleSectionHeading(
              context.tr(explore == null ? 'Fresh produce' : 'Fresh picks'),
              action: explore == null
                  ? context.tr('Sort')
                  : context.tr('View all'),
              onTap: explore ?? openFilters,
            ),
            const SizedBox(height: 12),
            if (products.isEmpty)
              KaksekarEmptyState(
                icon: Icons.search_off_rounded,
                title: context.tr('No listings found.'),
                subtitle: context.tr(
                  'Try a broader search or clear your filters.',
                ),
                action:
                    query.isNotEmpty || category != null || filters.hasActive
                    ? OutlinedButton(
                        onPressed: () {
                          _search.clear();
                          setState(() {
                            query = '';
                            category = null;
                            filters = const ProduceFilters();
                          });
                        },
                        child: Text(context.tr('Reset filters')),
                      )
                    : null,
              )
            else
              ProduceGrid(
                count: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];
                  return ProductCard(
                    product: product,
                    onRequest: (quantity) =>
                        _request(context, product, quantity),
                  );
                },
              ),
          ],
        );
      },
    );
  }

  void _request(BuildContext context, DemoProduct product, double quantity) {
    if (!context.mounted) return;
    final order = widget.store.request(product, quantity);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          order == null
              ? context.tr('Invalid quantity')
              : context.tr('Request {id} created', {'id': order.id}),
        ),
      ),
    );
  }
}
