import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/l10n/farm_language.dart';
import '../../shared/widgets/kaksekar_brand.dart';
import '../../shared/widgets/role_widgets.dart';

class DashboardMetrics extends StatelessWidget {
  const DashboardMetrics({super.key, required this.metrics});

  final List<({String label, String value, String? detail})> metrics;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 10.0;
        final columns =
            constraints.maxWidth < 270 ||
                MediaQuery.textScalerOf(context).scale(14) > 20
            ? 1
            : 2;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: 10,
          children: [
            for (final (index, metric) in metrics.indexed)
              SizedBox(
                width: width,
                child: Card(
                  color: index == 0 ? theme.colorScheme.primaryContainer : null,
                  shape: index == 0
                      ? RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: theme.colorScheme.primary.withValues(
                              alpha: 0.25,
                            ),
                          ),
                        )
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 5,
                      children: [
                        Text(
                          metric.label,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: index == 0
                                ? KaksekarCover.background
                                : theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          metric.value,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontSize: 19,
                            color: index == 0
                                ? theme.colorScheme.primary
                                : KaksekarCover.background,
                          ),
                        ),
                        if (metric.detail != null)
                          Text(
                            metric.detail!,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class SampleSalesTrend extends StatelessWidget {
  const SampleSalesTrend({super.key, this.onSales});

  final VoidCallback? onSales;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      RoleSectionHeading(
        context.tr('Sample TEST sales trend'),
        action: onSales == null ? null : context.tr('View sales'),
        onTap: onSales,
      ),
      const SizedBox(height: 10),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SvgPicture.asset(
                    'assets/figma/sample-sales-trend.svg',
                    semanticsLabel: context.tr('Sample TEST sales trend'),
                  ),
                ),
              ),
              KaksekarStatusLabel(
                context.tr('DEMO MODE • Sample data'),
                tone: KaksekarTone.warning,
                compact: true,
              ),
            ],
          ),
        ),
      ),
    ],
  );
}
