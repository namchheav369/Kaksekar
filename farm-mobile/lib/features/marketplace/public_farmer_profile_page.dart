import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../data/repositories/profile_repository.dart';
import '../../shared/widgets/kaksekar_brand.dart';
import '../../shared/widgets/product_card.dart';
import '../../shared/widgets/role_widgets.dart';

class PublicFarmerProfilePage extends StatefulWidget {
  const PublicFarmerProfilePage({
    super.key,
    required this.farmerId,
    required this.profiles,
    this.initialName,
    this.initialLocation,
    this.onRequestOrder,
    this.onRequireAuth,
  });

  final String farmerId;
  final ProfileRepository profiles;
  final String? initialName;
  final String? initialLocation;
  final Future<void> Function(String listingId, double quantity)?
  onRequestOrder;
  final Future<bool> Function()? onRequireAuth;

  @override
  State<PublicFarmerProfilePage> createState() =>
      _PublicFarmerProfilePageState();
}

class _PublicFarmerProfilePageState extends State<PublicFarmerProfilePage> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _profile;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final response = await widget.profiles.farmerProfile(widget.farmerId);
      final data = response.data;
      if (data is! Map) throw const FormatException();
      if (mounted) {
        setState(() => _profile = Map<String, dynamic>.from(data));
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not load farm profile.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final farmName =
        (_profile?['farmName'] as String?)?.trim().isNotEmpty == true
        ? (_profile!['farmName'] as String).trim()
        : widget.initialName ?? context.tr('Public farm profile');
    final location =
        (_profile?['location'] as String?)?.trim().isNotEmpty == true
        ? (_profile!['location'] as String).trim()
        : widget.initialLocation;
    final rawListings = _profile?['activeListings'];
    final listings = rawListings is List
        ? rawListings.whereType<Map>().map(Map<String, dynamic>.from).toList()
        : <Map<String, dynamic>>[];

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Public farm profile'))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                KaksekarCover(
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.storefront_outlined,
                          size: 28,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              farmName,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                                fontSize: 20,
                              ),
                            ),
                            if (location != null && location.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  location,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: KaksekarCover.foreground,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                RoleSectionHeading(context.tr('Active listings')),
                const SizedBox(height: 12),
                if (_loading && _profile == null)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_error != null && _profile == null)
                  KaksekarEmptyState(
                    icon: Icons.cloud_off_outlined,
                    title: context.tr(_error!),
                    action: OutlinedButton(
                      onPressed: _load,
                      child: Text(context.tr('Retry')),
                    ),
                  )
                else if (listings.isEmpty)
                  KaksekarEmptyState(
                    icon: Icons.eco_outlined,
                    title: context.tr('No active listings from this farm yet.'),
                  )
                else
                  ProduceGrid(
                    count: listings.length,
                    itemBuilder: (context, index) {
                      final item = listings[index];
                      final id = (item['id'] ?? '').toString();
                      final name = (item['title'] ?? context.tr('Listing'))
                          .toString();
                      final image =
                          item['imageUrl'] ??
                          item['image'] ??
                          item['thumbnailUrl'];
                      final quantity = item['quantity'] ?? item['availableQty'];
                      final unit = item['unit'] ?? '';
                      final available = double.tryParse('$quantity') ?? 0;
                      return ListingCard(
                        title: name,
                        farmer: farmName,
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
                        available: available,
                        unit: '$unit',
                        unitPrice: double.tryParse("${item['price']}"),
                        currency: "${item['currency'] ?? ''}",
                        description: item['description']?.toString(),
                        onRequireAuth: widget.onRequireAuth,
                        onAction:
                            id.isEmpty ||
                                available < 0.01 ||
                                widget.onRequestOrder == null
                            ? null
                            : (amount) => widget.onRequestOrder!(id, amount),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
