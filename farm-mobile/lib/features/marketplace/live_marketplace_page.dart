import 'produce_filters.dart';
import 'public_farmer_profile_page.dart';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../shared/widgets/product_card.dart';
import '../../shared/widgets/kaksekar_brand.dart';
import '../../shared/widgets/role_widgets.dart';

import '../../data/repositories/marketplace_repository.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/repositories/profile_repository.dart';

typedef _CatalogCategory = ({String value, String labelEn, String labelKm});

class LiveMarketplacePage extends StatefulWidget {
  const LiveMarketplacePage({
    super.key,
    required this.marketplace,
    required this.orders,
    this.profiles,
    this.acceptedOrders = 0,
    this.onOrders,
    this.onExplore,
    this.displayName,
    this.onRequireBuyerAuth,
  });
  final MarketplaceRepository marketplace;
  final OrderRepository orders;
  final ProfileRepository? profiles;
  final int acceptedOrders;
  final VoidCallback? onOrders;
  final VoidCallback? onExplore;
  final String? displayName;
  final Future<bool> Function()? onRequireBuyerAuth;

  @override
  State<LiveMarketplacePage> createState() => _LiveMarketplacePageState();
}

class _LiveMarketplacePageState extends State<LiveMarketplacePage> {
  static const _fallbackCategories = <_CatalogCategory>[
    (value: 'Vegetables', labelEn: 'Vegetables', labelKm: 'បន្លែ'),
    (value: 'Fruit', labelEn: 'Fruit', labelKm: 'ផ្លែឈើ'),
    (value: 'Rice', labelEn: 'Rice', labelKm: 'អង្ករ'),
  ];

  final _search = TextEditingController();
  bool _loading = true;
  bool _hasMore = false;
  bool _requesting = false;
  int _page = 0;
  int _loadVersion = 0;
  String _query = '';
  String? _category;
  ProduceFilters _filters = const ProduceFilters();
  String? _error;
  List<Map<String, dynamic>> _items = [];
  List<_CatalogCategory> _categories = _fallbackCategories;

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _load();
  }

  Future<void> _loadCategories() async {
    try {
      final response = await widget.marketplace.categories();
      final data = response.data;
      if (data is! List || !mounted) return;
      final parsed = <_CatalogCategory>[];
      for (final raw in data.whereType<Map>()) {
        final nameEn = raw['nameEn']?.toString().trim() ?? '';
        final nameKm = raw['nameKm']?.toString().trim() ?? '';
        if (nameEn.isEmpty) continue;
        parsed.add((
          value: nameEn,
          labelEn: nameEn,
          labelKm: nameKm.isEmpty ? nameEn : nameKm,
        ));
      }
      if (parsed.isNotEmpty) {
        setState(() => _categories = parsed);
      }
    } catch (_) {
      // Keep default fallback categories when catalog endpoint is unavailable.
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load({bool more = false}) async {
    if (more && _loading) return;
    final version = ++_loadVersion;
    final page = more ? _page + 1 : 0;
    if (!more) _query = _search.text.trim();
    setState(() {
      _loading = true;
      _error = null;
      if (!more) {
        _items = [];
        _hasMore = false;
      }
    });
    try {
      final response = await widget.marketplace.browse(
        query: _query,
        category: _category,
        availableOnly: _filters.availableOnly,
        minPrice: _filters.minPrice,
        maxPrice: _filters.maxPrice,
        minQty: _filters.minQty,
        sort: _filters.sort,
        page: page,
      );
      final data = response.data;
      final raw = data is List
          ? data
          : data is Map
          ? (data['content'] ?? data['items'] ?? data['data'] ?? [])
          : [];
      if (raw is! List) {
        throw const FormatException('Unexpected listings response');
      }
      if (mounted && version == _loadVersion) {
        final results = raw.whereType<Map>().map(Map<String, dynamic>.from);
        setState(() {
          _items = [if (more) ..._items, ...results];
          _page = page;
          _hasMore = data is Map && data['last'] == false && raw.isNotEmpty;
        });
      }
    } catch (_) {
      if (mounted && version == _loadVersion) {
        setState(
          () => _error =
              'Could not load listings. Check your connection and retry.',
        );
      }
    } finally {
      if (mounted && version == _loadVersion) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _openFilters() async {
    final filters = await showModalBottomSheet<ProduceFilters>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => ProduceFilterSheet(initial: _filters),
    );
    if (!mounted || filters == null) return;
    _filters = filters;
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isKhmer = Localizations.localeOf(context).languageCode == 'km';
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([_loadCategories(), _load()]);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            KaksekarHeading(
              widget.onExplore == null
                  ? context.tr('Explore produce')
                  : widget.displayName == null
                  ? context.tr('Fresh from local farms')
                  : context.tr('Welcome, {name}', {
                      'name': widget.displayName!,
                    }),
              context.tr(
                widget.onExplore == null
                    ? 'Find fresh produce near you.'
                    : 'Shop seasonal Cambodian produce.',
              ),
            ),
            const SizedBox(height: 16),
            if (widget.onExplore case final explore?) ...[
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
            ] else
              TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _load(),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: context.tr('Search listings'),
                  prefixIcon: IconButton(
                    tooltip: context.tr('Search listings'),
                    icon: const Icon(Icons.search_rounded),
                    onPressed: _load,
                  ),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_search.text.isNotEmpty)
                        IconButton(
                          tooltip: context.tr('Close'),
                          onPressed: () {
                            _search.clear();
                            _load();
                          },
                          icon: const Icon(Icons.close_rounded, size: 18),
                        ),
                      IconButton(
                        tooltip: context.tr('Filter produce'),
                        onPressed: _openFilters,
                        icon: Badge(
                          isLabelVisible: _filters.hasActive,
                          backgroundColor: theme.colorScheme.primary,
                          child: Icon(
                            Icons.tune_rounded,
                            color: _filters.hasActive
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            RoleChoices(
              scrollable: _categories.length > 3,
              items: [
                if (widget.onExplore == null)
                  (
                    label: context.tr('All produce'),
                    selected: _category == null,
                    onTap: () {
                      _category = null;
                      _load();
                    },
                  ),
                for (final category in _categories)
                  (
                    label: isKhmer ? category.labelKm : category.labelEn,
                    selected: _category == category.value,
                    onTap: () {
                      _category = _category == category.value
                          ? null
                          : category.value;
                      _load();
                    },
                  ),
              ],
            ),
            if (widget.acceptedOrders > 0 && widget.onOrders != null) ...[
              const SizedBox(height: 14),
              Material(
                color: KaksekarCover.background,
                borderRadius: BorderRadius.circular(16),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  onTap: widget.onOrders,
                  textColor: KaksekarCover.foreground,
                  iconColor: KaksekarCover.foreground,
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.local_shipping_outlined,
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(
                    context.tr('Review accepted orders'),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  subtitle: Text(
                    context.tr('Accepted orders: {count}', {
                      'count': widget.acceptedOrders,
                    }),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: KaksekarCover.foreground,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              ),
            ],
            const SizedBox(height: 18),
            RoleSectionHeading(
              context.tr(
                widget.onExplore == null ? 'Fresh produce' : 'Fresh picks',
              ),
              action: context.tr(
                widget.onExplore == null ? 'Sort' : 'View all',
              ),
              onTap: widget.onExplore ?? _openFilters,
            ),
            const SizedBox(height: 12),
            if (_loading && _items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null && _items.isEmpty)
              KaksekarEmptyState(
                icon: Icons.cloud_off_outlined,
                title: context.tr(_error!),
                action: OutlinedButton(
                  onPressed: _load,
                  child: Text(context.tr('Retry')),
                ),
              )
            else if (_items.isEmpty)
              KaksekarEmptyState(
                icon: Icons.search_off_rounded,
                title: context.tr('No listings found.'),
                subtitle: context.tr(
                  'Try a broader search or clear your filters.',
                ),
                action:
                    _query.isNotEmpty || _category != null || _filters.hasActive
                    ? OutlinedButton(
                        onPressed: () {
                          _search.clear();
                          _category = null;
                          _filters = const ProduceFilters();
                          _load();
                        },
                        child: Text(context.tr('Reset filters')),
                      )
                    : null,
              )
            else ...[
              ProduceGrid(
                count: _items.length,
                itemBuilder: (context, index) {
                  final item = _items[index];
                  final id = (item['id'] ?? item['listingId'] ?? '').toString();
                  final name =
                      (item['title'] ??
                              item['name'] ??
                              item['productName'] ??
                              context.tr('Listing'))
                          .toString();
                  final image =
                      item['imageUrl'] ?? item['image'] ?? item['thumbnailUrl'];
                  final quantity = item['quantity'] ?? item['availableQty'];
                  final unit = item['unit'] ?? '';
                  final available = double.tryParse('$quantity') ?? 0;
                  final farmerId = item['farmerId']?.toString();
                  final farmerName = (item['farmerName'] ?? item['farmName'])
                      ?.toString();
                  final location = item['location']?.toString();
                  return ListingCard(
                    title: name,
                    farmer: farmerName,
                    location: location,
                    detail: [item['category'], location]
                        .whereType<String>()
                        .where((part) => part.isNotEmpty)
                        .join(' · '),
                    price: [
                      "${item['price'] ?? '—'} ${item['currency'] ?? ''}"
                          .trim(),
                      if ('$unit'.isNotEmpty) '$unit',
                    ].join(' / '),
                    stock: context.tr('Stock: {quantity}', {
                      'quantity': '${quantity ?? '—'} $unit'.trim(),
                    }),
                    imageUrl: image is String ? image : null,
                    actionLabel: context.tr('Order'),
                    showAction: false,
                    available: available,
                    unit: '$unit',
                    unitPrice: double.tryParse("${item['price']}"),
                    currency: "${item['currency'] ?? ''}",
                    description: item['description']?.toString(),
                    onFarmerTap:
                        farmerId != null &&
                            farmerId.isNotEmpty &&
                            widget.profiles != null
                        ? () => Navigator.of(context).push<void>(
                            MaterialPageRoute(
                              builder: (_) => PublicFarmerProfilePage(
                                farmerId: farmerId,
                                profiles: widget.profiles!,
                                initialName: farmerName,
                                initialLocation: location,
                                onRequireAuth: widget.onRequireBuyerAuth,
                                onRequestOrder: _request,
                              ),
                            ),
                          )
                        : null,
                    onRequireAuth: widget.onRequireBuyerAuth,
                    onAction: id.isEmpty || available < 0.01 || _requesting
                        ? null
                        : (amount) => _request(id, amount),
                  );
                },
              ),
              if (_hasMore) ...[
                const SizedBox(height: 16),
                if (_error != null) ...[
                  KaksekarNoticeCard(
                    icon: Icons.error_outline_rounded,
                    body: context.tr(_error!),
                    tone: KaksekarTone.danger,
                  ),
                  const SizedBox(height: 10),
                ],
                OutlinedButton(
                  onPressed: _loading ? null : () => _load(more: true),
                  child: Text(
                    context.tr(_error == null ? 'Load more' : 'Retry'),
                  ),
                ),
                if (_loading) ...[
                  const SizedBox(height: 10),
                  const LinearProgressIndicator(),
                ],
              ],
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _request(String id, double amount) async {
    if (_requesting || !mounted) return;
    setState(() => _requesting = true);
    try {
      await widget.orders.create(id, amount);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Order request submitted.'))),
        );
      }
    } on DioException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr('Order request failed ({reason}).', {
                'reason':
                    error.response?.statusCode ?? context.tr('network error'),
              }),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _requesting = false);
    }
  }
}
