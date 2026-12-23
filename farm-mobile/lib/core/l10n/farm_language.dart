import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'khmer_strings.dart';

final _placeholder = RegExp(r'\{(\w+)\}');

enum FarmLocale {
  khmer('km', 'ខ្មែរ'),
  english('en', 'English');

  const FarmLocale(this.code, this.label);
  final String code;
  final String label;
}

class FarmLanguageController extends ChangeNotifier {
  static const _key = 'kaksekar.language';
  static const _storage = FlutterSecureStorage();
  FarmLocale _selected = FarmLocale.khmer;
  bool _changed = false;
  bool _disposed = false;
  Future<void> _pendingWrite = Future<void>.value();

  FarmLocale get selected => _selected;
  Locale get locale => Locale(selected.code);

  Future<void> load() async {
    try {
      final value =
          await _storage.read(key: _key) ??
          await _storage.read(key: 'farmz.language');
      if (_disposed || _changed || value != FarmLocale.english.code) return;
      _selected = FarmLocale.english;
      notifyListeners();
    } on PlatformException {
      // The in-memory locale remains available if storage is unavailable.
    } on MissingPluginException {
      // The host may not provide secure storage.
    }
  }

  void select(FarmLocale value) {
    _changed = true;
    _selected = value;
    notifyListeners();
    _pendingWrite = _pendingWrite.then((_) => _save(value));
  }

  Future<void> _save(FarmLocale value) async {
    try {
      await _storage.write(key: _key, value: value.code);
    } on PlatformException {
      // Keep the selected locale for this session.
    } on MissingPluginException {
      // The host may not provide secure storage.
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class FarmLanguage extends InheritedWidget {
  FarmLanguage({super.key, required this.controller, required super.child})
    : selected = controller.selected;

  final FarmLanguageController controller;
  final FarmLocale selected;

  static FarmLanguage of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FarmLanguage>()!;

  @override
  bool updateShouldNotify(FarmLanguage oldWidget) =>
      selected != oldWidget.selected;
}

extension FarmTranslation on BuildContext {
  String demoText(String text) {
    final khmer = Localizations.localeOf(this).languageCode == 'km';
    return khmer ? khmerDemoUnits[text] ?? text : englishDemoText[text] ?? text;
  }

  String statusLabel(String code) {
    if (!statusCodes.contains(code)) return code;
    final label = code.toLowerCase().replaceAll('_', ' ');
    final english = label[0].toUpperCase() + label.substring(1);
    return Localizations.localeOf(this).languageCode == 'km'
        ? khmerStrings[code] ?? english
        : english;
  }

  String tr(String message, [Map<String, Object> values = const {}]) {
    final translation = Localizations.localeOf(this).languageCode == 'km'
        ? khmerStrings[message] ?? message
        : message;
    return translation.replaceAllMapped(
      _placeholder,
      (match) => values[match[1]]?.toString() ?? match[0]!,
    );
  }
}

class FarmLanguageButton extends StatelessWidget {
  const FarmLanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = FarmLanguage.of(context).selected;
    return Tooltip(
      message: context.tr('Language'),
      child: FilledButton.tonalIcon(
        onPressed: () => chooseLanguage(context),
        icon: Icon(
          CupertinoIcons.globe,
          size: 16,
          color: theme.colorScheme.primary,
        ),
        label: Text(
          locale.code.toUpperCase(),
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
        style: FilledButton.styleFrom(
          minimumSize: const Size(44, 40),
          tapTargetSize: MaterialTapTargetSize.padded,
          backgroundColor: theme.colorScheme.primaryContainer,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    );
  }

  static Future<bool> chooseLanguage(BuildContext context) async {
    final language = FarmLanguage.of(context);
    final selected = await showModalBottomSheet<FarmLocale>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      useSafeArea: true,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 480),
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Spacer(),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: IconButton(
                          tooltip: MaterialLocalizations.of(sheetContext)
                              .closeButtonTooltip,
                          onPressed: () => Navigator.pop(sheetContext),
                          icon: SvgPicture.asset('assets/figma/close.svg'),
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  sheetContext.tr('Choose your language'),
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  sheetContext.tr('You can change this anytime in Settings.'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                for (final locale in [FarmLocale.english, FarmLocale.khmer])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      color: language.selected == locale
                          ? theme.colorScheme.primaryContainer
                          : theme.colorScheme.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: language.selected == locale
                              ? theme.colorScheme.primary
                              : theme.colorScheme.outlineVariant,
                          width: language.selected == locale ? 1.5 : 1,
                        ),
                      ),
                      child: ListTile(
                        minTileHeight: 60,
                        leading: Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: language.selected == locale
                                ? theme.colorScheme.surface
                                : theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            locale.code.toUpperCase(),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                        title: Text(
                          locale.label,
                          style: theme.textTheme.titleMedium,
                        ),
                        subtitle: Text(
                          locale == FarmLocale.english
                              ? 'Continue in English'
                              : 'បន្តជាភាសាខ្មែរ',
                          style: theme.textTheme.bodySmall,
                        ),
                        selected: language.selected == locale,
                        trailing: language.selected == locale
                            ? Icon(
                                Icons.check_circle_rounded,
                                color: theme.colorScheme.primary,
                              )
                            : SvgPicture.asset('assets/figma/chevron.svg'),
                        onTap: () => Navigator.pop(sheetContext, locale),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (context.mounted && selected != null && selected != language.selected) {
      language.controller.select(selected);
    }
    return selected != null;
  }
}

class FarmLanguageTile extends StatelessWidget {
  const FarmLanguageTile({super.key});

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
        child: Icon(
          CupertinoIcons.globe,
          size: 19,
          color: theme.colorScheme.primary,
        ),
      ),
      title: Text(context.tr('Language')),
      subtitle: Text(
        FarmLanguage.of(context).selected.label,
        style: theme.textTheme.bodySmall,
      ),
      trailing: Icon(
        CupertinoIcons.chevron_forward,
        size: 16,
        color: theme.colorScheme.onSurfaceVariant,
      ),
      onTap: () => FarmLanguageButton.chooseLanguage(context),
    );
  }
}
