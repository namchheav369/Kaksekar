import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import 'kaksekar_brand.dart';

Future<bool> confirmLogout(BuildContext context) async {
  return await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(dialogContext.tr('Log out?')),
          content: Text(dialogContext.tr('You can sign in again at any time.')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(dialogContext.tr('Cancel')),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(dialogContext.tr('Log out')),
            ),
          ],
        ),
      ) ??
      false;
}

class Greet extends StatelessWidget {
  const Greet({super.key, required this.name});
  final String name;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('Hello, {name} 👋', {'name': name}),
          style: theme.textTheme.headlineLarge,
        ),
        const SizedBox(height: 4),
        Text(
          context.tr('It\'s a good day for farming'),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class TitleRow extends StatelessWidget {
  const TitleRow({super.key, required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.titleLarge
        ?.copyWith(color: KaksekarCover.background, fontWeight: FontWeight.w700),
  );
}

class Stat extends StatelessWidget {
  const Stat({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.highlighted = false,
  });
  final String label, value;
  final IconData icon;
  final bool highlighted;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: highlighted ? theme.colorScheme.primaryContainer : null,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: highlighted
                    ? theme.colorScheme.surface
                    : theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Stats extends StatelessWidget {
  const Stats({
    super.key,
    required this.products,
    required this.orders,
    required this.sales,
  });
  final int products, orders;
  final double sales;
  @override
  Widget build(BuildContext context) => GridView.count(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    crossAxisCount: 2,
    crossAxisSpacing: 10,
    mainAxisSpacing: 10,
    childAspectRatio: 1.38,
    children: [
      Stat(
        label: context.tr('Sales'),
        value: '\$${sales.toStringAsFixed(0)}',
        icon: Icons.trending_up_rounded,
        highlighted: true,
      ),
      Stat(
        label: context.tr('Active products'),
        value: '$products',
        icon: Icons.inventory_2_outlined,
      ),
      Stat(
        label: context.tr('Orders placed'),
        value: '$orders',
        icon: Icons.receipt_long_outlined,
      ),
      Stat(
        label: context.tr('Reports'),
        value: 'TEST',
        icon: Icons.verified_outlined,
      ),
    ],
  );
}
