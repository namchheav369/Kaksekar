import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../shared/widgets/kaksekar_brand.dart';

class ProfileIdentity extends StatelessWidget {
  const ProfileIdentity({
    super.key,
    required this.name,
    required this.role,
    required this.onEdit,
    this.location,
  });

  final String? name;
  final String role;
  final String? location;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final initials = (name ?? '')
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2)
        .map((word) => word.characters.first.toUpperCase())
        .join();
    final theme = Theme.of(context);
    return KaksekarCover(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.35),
                    width: 2,
                  ),
                ),
                child: CircleAvatar(
                  radius: 28,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  foregroundColor: KaksekarCover.background,
                  child: initials.isEmpty
                      ? const Icon(Icons.person_outline)
                      : Text(
                          initials,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name ?? context.tr('Add your required full name.'),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontSize: 20,
                      ),
                    ),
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
                        [role, ?location].join(' · '),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: KaksekarCover.foreground,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: onEdit,
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.tertiary,
              backgroundColor: Colors.white.withValues(alpha: 0.1),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              minimumSize: const Size(48, 40),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: Text('${context.tr('Edit profile')}  →'),
          ),
        ],
      ),
    );
  }
}

typedef ProfileStat = ({String label, int? value, VoidCallback onTap});

class ProfileStatistics extends StatelessWidget {
  const ProfileStatistics({super.key, required this.items});

  final List<ProfileStat> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked =
            constraints.maxWidth < 280 ||
            MediaQuery.textScalerOf(context).scale(14) > 19;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (index, item) in items.indexed)
              SizedBox(
                width: stacked
                    ? constraints.maxWidth
                    : (constraints.maxWidth - 10) / 2,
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
                  child: InkWell(
                    onTap: item.onTap,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.label,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: index == 0
                                  ? KaksekarCover.background
                                  : theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${item.value ?? '—'}',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: index == 0
                                  ? theme.colorScheme.primary
                                  : KaksekarCover.background,
                            ),
                          ),
                        ],
                      ),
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

class ProfileSection extends StatelessWidget {
  const ProfileSection({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: KaksekarCover.background,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        child,
      ],
    ),
  );
}

class ProfileActionTile extends StatelessWidget {
  const ProfileActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      minTileHeight: 54,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 19, color: theme.colorScheme.primary),
      ),
      title: Text(title, style: theme.textTheme.bodyMedium),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!, style: theme.textTheme.bodySmall),
      trailing: Icon(
        Icons.chevron_right_rounded,
        size: 20,
        color: theme.colorScheme.onSurfaceVariant,
      ),
      onTap: onTap,
    );
  }
}

class MarketHelpTile extends StatelessWidget {
  const MarketHelpTile({super.key, this.reportIssue});
  final VoidCallback? reportIssue;
  @override
  Widget build(BuildContext context) => ProfileActionTile(
    icon: Icons.help_outline_rounded,
    title: context.tr('Help and information'),
    onTap: () => Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (c) => Scaffold(
          appBar: AppBar(),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                KaksekarHeading(
                  c.tr('Help and information'),
                  c.tr('Get help with your account or order.'),
                ),
                const SizedBox(height: 16),
                Card(
                  child: ExpansionTile(
                    title: Text(c.tr('Help and support')),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [
                      Text(
                        c.tr(
                          'Open Orders to check a request. For a delivery mismatch, check the actual quantity with the other party before confirming again.',
                        ),
                      ),
                    ],
                  ),
                ),
                if (reportIssue != null) ...[
                  const SizedBox(height: 12),
                  Card(
                    child: ProfileActionTile(
                      icon: Icons.flag_outlined,
                      title: c.tr('Report issue'),
                      onTap: reportIssue!,
                    ),
                  ),
                ],
                for (final page in const [
                  (
                    'Terms and conditions',
                    'Marketplace guidelines',
                    Icons.description_outlined,
                    [
                      (
                        'Orders',
                        'The farmer must accept the request. The unit price is agreed when the request is made.',
                      ),
                      (
                        'Delivery',
                        'Both sides must confirm the same delivered quantity before payment is due.',
                      ),
                      (
                        'TEST payments',
                        'TEST payments are simulated. No real money is transferred.',
                      ),
                    ],
                  ),
                  (
                    'Privacy policy',
                    'Account and order data',
                    Icons.shield_outlined,
                    [
                      (
                        'Account details',
                        'Use contact information only to arrange orders. Do not include passwords in issue reports.',
                      ),
                      (
                        'Listings',
                        'Listing details and public farm name may be visible to buyers.',
                      ),
                      (
                        'DEMO',
                        'DEMO uses sample data. LIVE uses your connected account.',
                      ),
                    ],
                  ),
                ])
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Card(
                      child: ProfileActionTile(
                        icon: page.$3,
                        title: c.tr(page.$1),
                        subtitle: c.tr(page.$2),
                        onTap: () => Navigator.push<void>(
                          c,
                          MaterialPageRoute(
                            builder: (d) => Scaffold(
                              appBar: AppBar(),
                              body: SafeArea(
                                child: ListView(
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    8,
                                    20,
                                    24,
                                  ),
                                  children: [
                                    KaksekarHeading(d.tr(page.$1), d.tr(page.$2)),
                                    const SizedBox(height: 16),
                                    Card(
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            for (
                                              var i = 0;
                                              i < page.$4.length;
                                              i++
                                            ) ...[
                                              Text(
                                                d.tr(page.$4[i].$1),
                                                style: Theme.of(d)
                                                    .textTheme
                                                    .titleMedium,
                                              ),
                                              const SizedBox(height: 6),
                                              Text(d.tr(page.$4[i].$2)),
                                              if (i < page.$4.length - 1)
                                                const Padding(
                                                  padding: EdgeInsets.symmetric(
                                                    vertical: 14,
                                                  ),
                                                  child: Divider(height: 1),
                                                ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                const Card(child: KaksekarAboutTile()),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
