import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../shared/widgets/entry_widgets.dart';
import '../../shared/widgets/kaksekar_brand.dart';

enum OnboardingResult { explore, signIn }

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, required this.onFinished});

  final ValueChanged<OnboardingResult> onFinished;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const _steps = [
    ('Kaksekar', 'From Farm to Market.', 'field.png', 385.0),
    (
      'Welcome to Kaksekar',
      'Buy fresh produce or sell directly to local customers.',
      'field.png',
      306.0,
    ),
    (
      'Fresh from local farms',
      'Discover seasonal produce, grown close to home.',
      'onboarding-tomatoes.png',
      320.0,
    ),
    (
      'Meet your local growers',
      'Buy directly from farmers who grow your food.',
      'farmer.png',
      320.0,
    ),
    (
      'Know what you’ll pay',
      'Both sides confirm the delivery quantity before payment is due.',
      'greens.png',
      300.0,
    ),
  ];
  int _step = 0;

  Future<void> _advance() async {
    if (_step == 1 && !await FarmLanguageButton.chooseLanguage(context)) return;
    if (!mounted) return;
    if (_step == _steps.length - 1) {
      widget.onFinished(OnboardingResult.explore);
    } else {
      setState(() => _step++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (title, detail, photo, height) = _steps[_step];
    final theme = Theme.of(context);
    return EntryScreen(
      onCountry: () => FarmLanguageButton.chooseLanguage(context),
      actions: [
        if (_step == 1) ...[
          FilledButton(
            onPressed: () => widget.onFinished(OnboardingResult.explore),
            child: Text(context.tr('Explore Kaksekar')),
          ),
          OutlinedButton(
            onPressed: _advance,
            child: Text(context.tr('Get started')),
          ),
          TextButton(
            onPressed: () => widget.onFinished(OnboardingResult.signIn),
            child: Text(context.tr('I already have an account')),
          ),
        ] else ...[
          FilledButton(
            onPressed: _advance,
            child: Text(
              context.tr(switch (_step) {
                0 => 'Continue',
                2 || 3 => 'Next',
                _ => 'Get started',
              }),
            ),
          ),
          if (_step == 2 || _step == 3)
            OutlinedButton(
              onPressed: () => widget.onFinished(OnboardingResult.explore),
              child: Text(context.tr('Skip')),
            ),
        ],
      ],
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Container(
            key: ValueKey(_step),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              context.tr('Grown close to home').toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          context.tr(title),
          style: theme.textTheme.displayLarge?.copyWith(
            color: KaksekarCover.background,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          context.tr(detail),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14154734),
                blurRadius: 18,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(
              aspectRatio: 350 / height,
              child: Image.asset(
                'assets/figma/$photo',
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),
          ),
        ),
        if (_step == 0) ...[
          const SizedBox(height: 16),
          Text(
            'KAKSEKAR / ${context.tr('Cambodia').toUpperCase()}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              letterSpacing: 0.6,
            ),
          ),
        ],
        if (_step >= 2) ...[
          const SizedBox(height: 18),
          Semantics(
            label: context.tr('Page {current} of 3', {'current': _step - 1}),
            child: Row(
              spacing: 6,
              children: [
                for (var i = 2; i <= 4; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    width: i == _step ? 28 : 8,
                    height: 6,
                    decoration: BoxDecoration(
                      color: i == _step
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
