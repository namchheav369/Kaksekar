import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../shared/widgets/entry_widgets.dart';
import '../../shared/widgets/kaksekar_brand.dart';
import 'profile_widgets.dart';

class GuestOrdersPage extends StatelessWidget {
  const GuestOrdersPage({
    super.key,
    required this.onSignIn,
    required this.onRegister,
  });

  final VoidCallback onSignIn;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
    children: [
      KaksekarHeading(
        context.tr('My orders'),
        context.tr('Follow requests, deliveries and payments.'),
      ),
      const SizedBox(height: 18),
      KaksekarEmptyState(
        icon: Icons.receipt_long_outlined,
        title: context.tr('Sign in to view your orders'),
        subtitle: context.tr(
          'Request produce, confirm deliveries, and track TEST payments with an account.',
        ),
        action: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton(
              onPressed: onSignIn,
              child: Text(context.tr('Sign in')),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: onRegister,
              child: Text(context.tr('Create an account')),
            ),
          ],
        ),
      ),
    ],
  );
}

class GuestProfilePage extends StatelessWidget {
  const GuestProfilePage({
    super.key,
    required this.onSignIn,
    required this.onRegister,
    required this.onSell,
  });

  final VoidCallback onSignIn;
  final VoidCallback onRegister;
  final VoidCallback onSell;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        KaksekarHeading(context.tr('My profile'), context.tr('Guest mode')),
        const SizedBox(height: 14),
        KaksekarCover(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_outline_rounded,
                      size: 26,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('Exploring as a guest'),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontSize: 19,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          context.tr(
                            'Sign in to order fresh produce or list your harvest.',
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: KaksekarCover.foreground,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: KaksekarCover.background,
                      ),
                      onPressed: onSignIn,
                      child: Text(context.tr('Sign in')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.45),
                        ),
                      ),
                      onPressed: onRegister,
                      child: Text(context.tr('Create an account')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        EntryOption(
          icon: Icons.agriculture_outlined,
          title: context.tr('Sell your harvest'),
          subtitle: context.tr(
            'Create a farmer account to list produce and manage orders.',
          ),
          onTap: onSell,
        ),
        ProfileSection(
          title: context.tr('Account settings'),
          child: const Card(child: FarmLanguageTile()),
        ),
        ProfileSection(
          title: context.tr('Support and information'),
          child: const Card(child: MarketHelpTile()),
        ),
      ],
    );
  }
}
