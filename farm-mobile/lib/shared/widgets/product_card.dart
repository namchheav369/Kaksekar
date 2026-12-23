import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../core/demo/demo_store.dart';
import 'kaksekar_brand.dart';
import 'produce_review.dart';
import '../../features/marketplace/order_quantity_dialog.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onRequest,
  });
  final DemoProduct product;
  final ValueChanged<double> onRequest;
  @override
  Widget build(BuildContext context) => ListingCard(
    title: context.demoText(product.title),
    detail: [
      context.tr(product.category),
      context.demoText(product.location),
    ].join(' • '),
    farmer: context.demoText(product.farmer),
    location: context.demoText(product.location),
    price:
        '\$${product.price.toStringAsFixed(2)} / ${context.demoText(product.unit)}',
    stock: context.tr('Stock: {quantity}', {
      'quantity': product.stock.toStringAsFixed(0),
    }),
    actionLabel: context.tr('Request order'),
    showAction: false,
    available: product.stock,
    unit: context.demoText(product.unit),
    unitPrice: product.price,
    currency: 'USD',
    onAction: product.stock >= 0.01 ? onRequest : null,
    imageAsset: product.photo,
  );
}

class ListingCard extends StatelessWidget {
  const ListingCard({
    super.key,
    required this.title,
    required this.detail,
    required this.price,
    required this.stock,
    required this.actionLabel,
    required this.onAction,
    required this.available,
    required this.unit,
    required this.currency,
    required this.unitPrice,
    this.description,
    this.farmer,
    this.location,
    this.showAction = false,
    this.imageUrl,
    this.imageAsset,
    this.onFarmerTap,
    this.onRequireAuth,
  });

  final double available;
  final double? unitPrice;
  final String currency, unit;
  final String? description, farmer, location;
  final String title;
  final String detail;
  final String price;
  final String stock;
  final String actionLabel;
  final ValueChanged<double>? onAction;
  final bool showAction;
  final String? imageUrl;
  final String? imageAsset;
  final VoidCallback? onFarmerTap;
  final Future<bool> Function()? onRequireAuth;

  Widget _photo(BuildContext context, {bool expanded = false}) {
    final theme = Theme.of(context);
    final placeholder = ColoredBox(
      color: theme.colorScheme.primaryContainer,
      child: Icon(
        CupertinoIcons.leaf_arrow_circlepath,
        color: theme.colorScheme.primary,
      ),
    );
    final asset = expanded && imageAsset == 'assets/figma/tomatoes.png'
        ? 'assets/figma/onboarding-tomatoes.png'
        : imageAsset;
    final url = imageUrl;
    if (asset != null) {
      return Image.asset(asset, fit: BoxFit.cover, excludeFromSemantics: true);
    }
    if (url == null || url.isEmpty) return placeholder;
    return Image.network(
      url,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => placeholder,
    );
  }

  Future<void> _showDetails(BuildContext context) async {
    var quantity = available < 1 ? available : 1.0;
    String total() => '$currency ${(quantity * unitPrice!).toStringAsFixed(2)}';
    String amount() =>
        '${quantity.toString().replaceFirst(RegExp(r'\.0$'), '')} $unit';
    final request = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => StatefulBuilder(
          builder: (context, refresh) {
            final theme = Theme.of(context);
            final hasPhoto =
                imageAsset != null || (imageUrl?.isNotEmpty ?? false);
            void openGallery() {
              if (!hasPhoto) return;
              Navigator.push<void>(
                context,
                MaterialPageRoute(
                  builder: (c) => Scaffold(
                    appBar: AppBar(title: Text(title)),
                    body: SafeArea(
                      child: PageView(
                        children: [
                          InteractiveViewer(
                            child: Center(child: _photo(c, expanded: true)),
                          ),
                          if (imageAsset == 'assets/figma/tomatoes.png')
                            InteractiveViewer(
                              child: Center(
                                child: Image.asset(
                                  'assets/figma/tomatoes-alternate.png',
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }

            return Scaffold(
              appBar: AppBar(
                actions: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 20),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          KaksekarBrand.name.toUpperCase(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              body: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 580),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    children: [
                      KaksekarHeading(title, detail),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: hasPhoto ? openGallery : null,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x14154734),
                                blurRadius: 16,
                                offset: Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: AspectRatio(
                              aspectRatio: 350 / 210,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  _photo(context, expanded: true),
                                  if (hasPhoto)
                                    PositionedDirectional(
                                      end: 12,
                                      bottom: 12,
                                      child: Material(
                                        color: const Color(0xcc112d21),
                                        borderRadius: BorderRadius.circular(20),
                                        child: InkWell(
                                          onTap: openGallery,
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 7,
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.photo_library_outlined,
                                                  size: 15,
                                                  color: Colors.white,
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  context.tr(
                                                    'View harvest photo',
                                                  ),
                                                  style: theme
                                                      .textTheme
                                                      .labelSmall
                                                      ?.copyWith(
                                                        color: Colors.white,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  price,
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(
                                        color: theme.colorScheme.primary,
                                      ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              KaksekarStatusLabel(
                                stock,
                                tone: available >= 0.01
                                    ? KaksekarTone.success
                                    : KaksekarTone.danger,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (farmer?.isNotEmpty ?? false) ...[
                        const SizedBox(height: 12),
                        Card(
                          child: ListTile(
                            minTileHeight: 60,
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.storefront_outlined,
                                size: 20,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            title: Text(
                              farmer!,
                              style: theme.textTheme.titleMedium,
                            ),
                            subtitle: location == null
                                ? null
                                : Text(
                                    location!,
                                    style: theme.textTheme.bodySmall,
                                  ),
                            trailing: Icon(
                              Icons.chevron_right_rounded,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            onTap:
                                onFarmerTap ??
                                () => showModalBottomSheet<void>(
                                  context: context,
                                  showDragHandle: true,
                                  builder: (c) => SafeArea(
                                    child: SingleChildScrollView(
                                      padding: const EdgeInsets.fromLTRB(
                                        20,
                                        4,
                                        20,
                                        24,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          KaksekarHeading(
                                            farmer!,
                                            location ?? detail,
                                          ),
                                          const SizedBox(height: 16),
                                          Card(
                                            child: ListTile(
                                              leading: ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                child: SizedBox.square(
                                                  dimension: 48,
                                                  child: _photo(c),
                                                ),
                                              ),
                                              title: Text(title),
                                              subtitle: Text(price),
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                          OutlinedButton(
                                            onPressed: () => Navigator.pop(c),
                                            child: Text(c.tr('Close')),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                          ),
                        ),
                      ],
                      if (description?.isNotEmpty ?? false) ...[
                        const SizedBox(height: 20),
                        Text(
                          context.tr('About this harvest'),
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          description!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Card(
                        color: theme.colorScheme.primaryContainer.withValues(
                          alpha: 0.45,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: theme.colorScheme.primary.withValues(
                              alpha: 0.35,
                            ),
                          ),
                        ),
                        child: ListTile(
                          minTileHeight: 62,
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.shopping_bag_outlined,
                              size: 20,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          title: Text(
                            context.tr('Quantity ({unit})', {'unit': amount()}),
                            style: theme.textTheme.titleMedium,
                          ),
                          subtitle: unitPrice == null
                              ? null
                              : Text(
                                  "${context.tr('Estimate')} · ${total()}",
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            color: theme.colorScheme.primary,
                          ),
                          onTap: onAction == null
                              ? null
                              : () async {
                                  final next = await showOrderQuantityDialog(
                                    context,
                                    title,
                                    unit,
                                    available,
                                    quantity,
                                  );
                                  if (next != null && context.mounted) {
                                    refresh(() => quantity = next);
                                  }
                                },
                        ),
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
                          onPressed: onAction == null || unitPrice == null
                              ? null
                              : () async {
                                  if (onRequireAuth != null) {
                                    final allowed = await onRequireAuth!();
                                    if (!allowed || !context.mounted) return;
                                  }
                                  final confirmed = await Navigator.push<bool>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (c) => ProduceReview(
                                        title: title,
                                        price: price,
                                        quantity: amount(),
                                        estimate: total(),
                                        photo: _photo(c),
                                      ),
                                    ),
                                  );
                                  if (confirmed == true && context.mounted) {
                                    Navigator.pop(context, true);
                                  }
                                },
                          child: Text(context.tr('Request order')),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    if (request == true && context.mounted) onAction?.call(quantity);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: () => _showDetails(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1.36,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _photo(context),
                  PositionedDirectional(
                    start: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: available >= 0.01
                            ? const Color(0xd9112d21)
                            : const Color(0xd9991b1b),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        stock,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontSize: 10.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  if (detail.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    price,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (showAction)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton(
                        onPressed: onAction == null
                            ? null
                            : () => _showDetails(context),
                        child: Text(actionLabel),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProduceGrid extends StatelessWidget {
  const ProduceGrid({
    super.key,
    required this.count,
    required this.itemBuilder,
  });

  final int count;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final largeText = MediaQuery.textScalerOf(context).scale(14) > 19;
      final columns = constraints.maxWidth < 280 || largeText
          ? 1
          : constraints.maxWidth < 620
          ? 2
          : 3;
      const gap = 12.0;
      final cardWidth = (constraints.maxWidth - (columns - 1) * gap) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (var index = 0; index < count; index++)
            SizedBox(width: cardWidth, child: itemBuilder(context, index)),
        ],
      );
    },
  );
}
