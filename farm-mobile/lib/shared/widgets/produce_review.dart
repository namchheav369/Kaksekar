import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import 'kaksekar_brand.dart';

class ProduceReview extends StatelessWidget {
  const ProduceReview({
    super.key,
    required this.title,
    required this.price,
    required this.quantity,
    this.estimate,
    this.photo,
    this.editing = false,
  });
  final String title, price, quantity;
  final String? estimate;
  final Widget? photo;
  final bool editing;
  @override
  Widget build(BuildContext context) {
    final buyer = estimate != null;
    final theme = Theme.of(context);
    Widget pair(String label, String value, {bool emphasize = false}) =>
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  context.tr(label),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style:
                      (emphasize
                              ? theme.textTheme.titleLarge
                              : theme.textTheme.titleSmall)
                          ?.copyWith(
                            color: emphasize
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                ),
              ),
            ],
          ),
        );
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
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                KaksekarHeading(
                  context.tr(buyer ? 'Review your request' : 'Preview listing'),
                  context.tr(
                    buyer
                        ? 'Check the details before you send to the farmer.'
                        : 'This is what buyers will see.',
                  ),
                ),
                const SizedBox(height: 18),
                if (buyer) ...[
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          minTileHeight: 68,
                          leading: photo == null
                              ? null
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: SizedBox.square(
                                    dimension: 52,
                                    child: photo,
                                  ),
                                ),
                          title: Text(
                            title,
                            style: theme.textTheme.titleMedium,
                          ),
                          subtitle: Text(
                            '$quantity · $price',
                            style: theme.textTheme.bodySmall,
                          ),
                          trailing: Icon(
                            Icons.chevron_right_rounded,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          onTap: () => Navigator.pop(context),
                        ),
                        const Divider(height: 1),
                        pair('Estimate', estimate!, emphasize: true),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  KaksekarNoticeCard(
                    icon: Icons.info_outline_rounded,
                    title: context.tr('No payment now'),
                    body: context.tr(
                      'The final amount is based on the delivered quantity confirmed by both sides.',
                    ),
                    tone: KaksekarTone.warning,
                  ),
                ] else ...[
                  Card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (photo != null)
                          AspectRatio(aspectRatio: 350 / 210, child: photo),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                          child: Text(
                            title,
                            style: theme.textTheme.headlineSmall,
                          ),
                        ),
                        const Divider(height: 1),
                        pair('Unit price', price, emphasize: true),
                        const Divider(height: 1),
                        pair('Available stock', quantity),
                      ],
                    ),
                  ),
                ],
              ],
            ),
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
              constraints: const BoxConstraints(maxWidth: 520),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(
                    context.tr(
                      buyer
                          ? 'Submit request'
                          : editing
                          ? 'Save'
                          : 'Publish listing',
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
