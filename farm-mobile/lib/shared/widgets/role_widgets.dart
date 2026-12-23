import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'kaksekar_brand.dart';

class RoleChoices extends StatelessWidget {
  const RoleChoices({super.key, required this.items, this.scrollable = false});

  final List<({String label, bool selected, VoidCallback onTap})> items;
  final bool scrollable;

  Widget _pill(
    BuildContext context,
    ({String label, bool selected, VoidCallback onTap}) item,
  ) {
    final theme = Theme.of(context);
    return Semantics(
      selected: item.selected,
      child: Material(
        color: item.selected
            ? KaksekarCover.background
            : theme.colorScheme.surface,
        shape: StadiumBorder(
          side: BorderSide(
            color: item.selected
                ? KaksekarCover.background
                : theme.colorScheme.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: item.onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 42),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: Center(
                widthFactor: 1,
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: item.selected
                        ? Colors.white
                        : theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (scrollable) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: Row(
          spacing: 8,
          children: [for (final item in items) _pill(context, item)],
        ),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [for (final item in items) _pill(context, item)],
    );
  }
}

class RoleSectionHeading extends StatelessWidget {
  const RoleSectionHeading(this.title, {super.key, this.action, this.onTap});

  final String title;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              color: KaksekarCover.background,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (action != null)
          TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: const Size(44, 40),
            ),
            child: Text(action!),
          ),
      ],
    );
  }
}

class ProduceSearchTile extends StatelessWidget {
  const ProduceSearchTile({
    super.key,
    required this.title,
    required this.detail,
    required this.onTap,
  });

  final String title;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: ListTile(
        minTileHeight: 58,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            Icons.search_rounded,
            size: 20,
            color: theme.colorScheme.primary,
          ),
        ),
        title: Text(title, style: theme.textTheme.labelLarge),
        subtitle: Text(detail, style: theme.textTheme.bodySmall),
        trailing: SvgPicture.asset('assets/figma/chevron.svg'),
        onTap: onTap,
      ),
    );
  }
}
