import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/l10n/farm_language.dart';

enum FarmZTone { success, info, warning, danger, neutral }

FarmZTone farmZToneForStatus(String raw) {
  switch (raw.trim().toUpperCase()) {
    case 'COMPLETED':
    case 'VERIFIED':
    case 'ACTIVE':
      return FarmZTone.success;
    case 'ACCEPTED':
      return FarmZTone.info;
    case 'REQUESTED':
    case 'DELIVERED':
    case 'AWAITING_PAYMENT':
    case 'REPORTED':
    case 'PENDING':
      return FarmZTone.warning;
    case 'DECLINED':
    case 'CANCELLED':
    case 'FAILED':
    case 'EXPIRED':
    case 'OUT_OF_STOCK':
      return FarmZTone.danger;
    default:
      return FarmZTone.neutral;
  }
}

class FarmZBrand extends StatelessWidget {
  const FarmZBrand({super.key});

  static const name = 'Kaksekar';
  static const khmerName = 'ហ្វាមហ្ស៊ី';
  static const tagline = 'From Farm to Market.';
  static const description =
      'Agricultural Marketplace & Digital Payment Platform.';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.asset('assets/farmz-mark.png', width: 64, height: 64),
        ),
        const SizedBox(height: 10),
        Text(name, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 2),
        Text(
          khmerName,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          context.tr(tagline),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class FarmZWordmark extends StatelessWidget {
  const FarmZWordmark({super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.tertiary,
          borderRadius: BorderRadius.circular(11),
        ),
        child: SvgPicture.asset('assets/figma/leaf.svg', width: 20, height: 20),
      ),
      const SizedBox(width: 10),
      Flexible(
        child: Text(
          FarmZBrand.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontSize: 20, letterSpacing: -0.3),
        ),
      ),
    ],
  );
}

class FarmZHeading extends StatelessWidget {
  const FarmZHeading(this.title, this.subtitle, {super.key});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.headlineLarge),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class FarmZMarketBanner extends StatelessWidget {
  const FarmZMarketBanner({
    super.key,
    required this.onExplore,
    this.farmer = false,
  });

  final VoidCallback onExplore;
  final bool farmer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff154734), Color(0xff1d5f43)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18154734),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onExplore,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 5,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 18, 12, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            context
                                .tr(
                                  farmer
                                      ? 'Your farm at a glance.'
                                      : 'Field to table',
                                )
                                .toUpperCase(),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.tertiary,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          context.tr(
                            farmer
                                ? 'A fresh start for your farm.'
                                : 'Fresh from local farms.',
                          ),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontSize: 20,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                '${context.tr(farmer ? 'View today’s orders' : 'Shop this week’s harvest')}  →',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: FarmZCover.foreground,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        farmer
                            ? 'assets/figma/farmer.png'
                            : 'assets/figma/field.png',
                        fit: BoxFit.cover,
                        semanticLabel: context.tr('Local farm'),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              const Color(0xff1b583e).withValues(alpha: 0.55),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 0.45],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FarmZCover extends StatelessWidget {
  const FarmZCover({
    super.key,
    required this.child,
    this.photo = false,
    this.radius = 20,
  });

  static const background = Color(0xff154734);
  static const foreground = Color(0xffd7efe0);

  final Widget child;
  final bool photo;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: photo
          ? null
          : const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xff154734), Color(0xff1e6045)],
            ),
      color: photo ? background : null,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: const [
        BoxShadow(
          color: Color(0x14154734),
          blurRadius: 14,
          offset: Offset(0, 5),
        ),
      ],
      image: photo
          ? const DecorationImage(
              image: AssetImage('assets/farmz-market-hero.jpg'),
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(
                Color(0x880d2e20),
                BlendMode.srcOver,
              ),
            )
          : null,
    ),
    child: DefaultTextStyle.merge(
      style: const TextStyle(color: foreground),
      child: child,
    ),
  );
}

class FarmZProfileCover extends StatelessWidget {
  const FarmZProfileCover({
    super.key,
    required this.name,
    required this.farmer,
    this.detail,
  });

  final String name;
  final bool farmer;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FarmZCover(
      child: Row(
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
              radius: 30,
              backgroundImage: AssetImage(
                farmer ? 'assets/figma/farmer.png' : 'assets/figma/buyer.png',
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontSize: 20,
                  ),
                ),
                if (detail != null && detail!.isNotEmpty) ...[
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
                      detail!,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: FarmZCover.foreground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FarmZStatusLabel extends StatelessWidget {
  const FarmZStatusLabel(
    this.label, {
    super.key,
    this.tone = FarmZTone.success,
    this.compact = false,
  });

  final String label;
  final FarmZTone tone;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (bg, fg, dot) = switch (tone) {
      FarmZTone.success => (
        const Color(0xffe6f5ec),
        const Color(0xff14532d),
        const Color(0xff1e8a4c),
      ),
      FarmZTone.info => (
        const Color(0xffe0f2fe),
        const Color(0xff075985),
        const Color(0xff0284c7),
      ),
      FarmZTone.warning => (
        const Color(0xfffef3c7),
        const Color(0xff92400e),
        const Color(0xffd97706),
      ),
      FarmZTone.danger => (
        const Color(0xfffee2e2),
        const Color(0xff991b1b),
        const Color(0xffdc2626),
      ),
      FarmZTone.neutral => (
        const Color(0xfff1f5f2),
        const Color(0xff47554d),
        const Color(0xff6b7c72),
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 10,
          vertical: compact ? 3 : 5,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    (compact
                            ? theme.textTheme.labelSmall
                            : theme.textTheme.labelMedium)
                        ?.copyWith(color: fg, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FarmZEmptyState extends StatelessWidget {
  const FarmZEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 24, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: FarmZCover.background,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (subtitle != null && subtitle!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

class FarmZNoticeCard extends StatelessWidget {
  const FarmZNoticeCard({
    super.key,
    required this.icon,
    this.title,
    required this.body,
    this.tone = FarmZTone.warning,
  });

  final IconData icon;
  final String? title;
  final String body;
  final FarmZTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (bg, border, accent) = switch (tone) {
      FarmZTone.warning => (
        const Color(0xfffef7e6),
        const Color(0xfff3dfa9),
        const Color(0xff92400e),
      ),
      FarmZTone.danger => (
        const Color(0xfffef2f2),
        const Color(0xfffecaca),
        const Color(0xff991b1b),
      ),
      FarmZTone.info => (
        const Color(0xfff0f9ff),
        const Color(0xffbae6fd),
        const Color(0xff075985),
      ),
      FarmZTone.success => (
        const Color(0xffedf8f0),
        const Color(0xffbbf0cc),
        const Color(0xff154734),
      ),
      FarmZTone.neutral => (
        const Color(0xfff3f6f4),
        const Color(0xffe1e8e3),
        const Color(0xff4b5563),
      ),
    };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 20, color: accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null && title!.isNotEmpty) ...[
                  Text(
                    title!,
                    style: theme.textTheme.labelLarge?.copyWith(color: accent),
                  ),
                  const SizedBox(height: 3),
                ],
                Text(
                  body,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

ThemeData farmZTheme({bool khmer = false}) {
  const accent = Color(0xff1e8a4c);
  const background = Color(0xfff5f8f4);
  const ink = Color(0xff1b2620);
  const muted = Color(0xff5f6f66);
  const divider = Color(0xffe2eae3);
  final font = khmer ? 'Noto Sans Khmer' : 'Inter';
  final fallback = [khmer ? 'Inter' : 'Noto Sans Khmer'];
  final colors = ColorScheme.fromSeed(seedColor: accent).copyWith(
    primary: accent,
    primaryContainer: const Color(0xffe8f5ec),
    onPrimaryContainer: FarmZCover.background,
    secondary: muted,
    tertiary: const Color(0xfff4b942),
    onTertiary: const Color(0xff11382c),
    error: const Color(0xffdc2626),
    surface: Colors.white,
    onSurface: ink,
    onSurfaceVariant: muted,
    outlineVariant: divider,
  );
  final corners = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: font,
    fontFamilyFallback: fallback,
    textTheme: TextTheme(
      displayLarge: TextStyle(
        fontSize: 34,
        height: khmer ? 1.32 : 1.18,
        fontWeight: FontWeight.w700,
        letterSpacing: khmer ? 0 : -0.9,
      ),
      headlineLarge: TextStyle(
        color: FarmZCover.background,
        fontSize: 26,
        height: khmer ? 1.35 : 1.24,
        fontWeight: FontWeight.w700,
        letterSpacing: khmer ? 0 : -0.6,
      ),
      headlineSmall: TextStyle(
        color: FarmZCover.background,
        fontSize: 20,
        height: khmer ? 1.35 : 1.28,
        fontWeight: FontWeight.w700,
        letterSpacing: khmer ? 0 : -0.2,
      ),
      titleLarge: TextStyle(
        color: FarmZCover.background,
        fontSize: 16,
        height: khmer ? 1.42 : 1.35,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
      titleMedium: TextStyle(
        color: FarmZCover.background,
        fontSize: 15,
        height: khmer ? 1.42 : 1.35,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
      titleSmall: TextStyle(
        color: ink,
        fontSize: 14,
        height: khmer ? 1.4 : 1.35,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        height: khmer ? 1.6 : 1.5,
        letterSpacing: 0,
      ),
      bodySmall: TextStyle(
        fontSize: 12.5,
        height: khmer ? 1.5 : 1.4,
        color: muted,
        letterSpacing: 0,
      ),
      labelLarge: const TextStyle(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
      labelMedium: const TextStyle(
        fontSize: 13,
        height: 18 / 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
      labelSmall: const TextStyle(
        fontSize: 11.5,
        height: 16 / 11.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
    ),
    colorScheme: colors,
    scaffoldBackgroundColor: background,
    splashColor: accent.withValues(alpha: 0.08),
    highlightColor: accent.withValues(alpha: 0.04),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      toolbarHeight: 56,
      titleSpacing: 20,
      backgroundColor: background,
      foregroundColor: ink,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        color: FarmZCover.background,
        fontFamily: font,
        fontFamilyFallback: fallback,
        fontSize: 18,
        height: 1.3,
        fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: colors.surface,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: corners.copyWith(side: const BorderSide(color: divider)),
      clipBehavior: Clip.antiAlias,
    ),
    dividerTheme: const DividerThemeData(
      color: divider,
      thickness: 1,
      space: 1,
    ),
    expansionTileTheme: const ExpansionTileThemeData(
      shape: Border(),
      collapsedShape: Border(),
      tilePadding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: FarmZCover.background,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      contentTextStyle: TextStyle(
        color: Colors.white,
        fontFamily: font,
        fontFamilyFallback: fallback,
        fontSize: 14,
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      dragHandleColor: Color(0xffcbd6cd),
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: accent,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surface,
      hintStyle: const TextStyle(color: Color(0xff8c9b92)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xffdc2626)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xffdc2626), width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 50),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: TextStyle(
          fontFamily: font,
          fontFamilyFallback: fallback,
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 50),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        backgroundColor: colors.surface,
        foregroundColor: FarmZCover.background,
        side: const BorderSide(color: divider),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: TextStyle(
          fontFamily: font,
          fontFamilyFallback: fallback,
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: accent,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: TextStyle(
          fontFamily: font,
          fontFamilyFallback: fallback,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: colors.surface,
      selectedColor: colors.primaryContainer,
      side: const BorderSide(color: divider),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
    ),
  );
}

class FarmZAboutTile extends StatelessWidget {
  const FarmZAboutTile({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      minTileHeight: 52,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          CupertinoIcons.info,
          size: 19,
          color: theme.colorScheme.primary,
        ),
      ),
      trailing: Icon(
        CupertinoIcons.chevron_forward,
        size: 16,
        color: theme.colorScheme.onSurfaceVariant,
      ),
      title: Text(context.tr('About Kaksekar')),
      onTap: () => showAboutDialog(
        context: context,
        applicationName: FarmZBrand.name,
        applicationIcon: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset('assets/farmz-mark.png', width: 48),
        ),
        children: [
          const Text(FarmZBrand.khmerName),
          const SizedBox(height: 4),
          Text(context.tr(FarmZBrand.tagline)),
          const SizedBox(height: 6),
          Text(context.tr(FarmZBrand.description)),
        ],
      ),
    );
  }
}
