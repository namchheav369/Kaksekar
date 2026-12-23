import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/l10n/farm_language.dart';
import 'kaksekar_brand.dart';

class EntryScreen extends StatelessWidget {
  const EntryScreen({
    super.key,
    required this.children,
    this.actions = const [],
    this.onBack,
    this.onCountry,
    this.showWordmark = true,
  });

  final List<Widget> children;
  final List<Widget> actions;
  final VoidCallback? onBack;
  final VoidCallback? onCountry;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final countryLabel = Text(
      showWordmark ? context.tr('Cambodia').toUpperCase() : 'KAKSEKAR',
      style: theme.textTheme.labelSmall?.copyWith(
        color: theme.colorScheme.primary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
      ),
    );
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: onBack == null ? null : BackButton(onPressed: onBack),
        title: showWordmark ? const KaksekarWordmark() : null,
        actions: [
          if (onCountry == null)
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
                  child: countryLabel,
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: TextButton(
                onPressed: onCountry,
                style: TextButton.styleFrom(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: countryLabel,
              ),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: actions.isEmpty,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              key: ValueKey(children.first.key),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: children,
            ),
          ),
        ),
      ),
      bottomNavigationBar: actions.isEmpty
          ? null
          : DecoratedBox(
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
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 10,
                      children: [
                        for (final action in actions)
                          ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 50),
                            child: action,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class EntryOption extends StatelessWidget {
  const EntryOption({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.icon,
    this.selected = false,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final IconData? icon;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: selected
          ? theme.colorScheme.primaryContainer
          : theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected
              ? theme.colorScheme.primary
              : theme.colorScheme.outlineVariant,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: ListTile(
        minTileHeight: 64,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: icon == null
            ? null
            : Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: selected
                      ? theme.colorScheme.surface
                      : theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 21, color: theme.colorScheme.primary),
              ),
        title: Text(title, style: theme.textTheme.titleMedium),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(subtitle, style: theme.textTheme.bodySmall),
        ),
        trailing: SvgPicture.asset('assets/figma/chevron.svg'),
        onTap: onTap,
      ),
    );
  }
}

class EntryField extends StatefulWidget {
  const EntryField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.initialValue,
    this.onChanged,
    this.validator,
    this.keyboardType,
    this.autofillHints,
    this.password = false,
    this.enabled = true,
    this.highlight = false,
    this.maxLength,
    this.onSubmitted,
    this.invalid = false,
    this.prefixIcon,
  });

  final String label;
  final String? hint;
  final TextEditingController? controller;
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final bool password;
  final bool enabled;
  final bool highlight;
  final int? maxLength;
  final ValueChanged<String>? onSubmitted;
  final bool invalid;
  final IconData? prefixIcon;

  @override
  State<EntryField> createState() => _EntryFieldState();
}

class _EntryFieldState extends State<EntryField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderColor = widget.invalid
        ? theme.colorScheme.error
        : theme.colorScheme.outlineVariant;
    return TextFormField(
      controller: widget.controller,
      initialValue: widget.initialValue,
      enabled: widget.enabled,
      keyboardType: widget.keyboardType,
      autofillHints: widget.autofillHints,
      obscureText: widget.password && !_visible,
      autocorrect: !widget.password,
      enableSuggestions: !widget.password,
      maxLength: widget.maxLength,
      onChanged: widget.onChanged,
      validator: widget.validator,
      onFieldSubmitted: widget.onSubmitted,
      textInputAction: widget.onSubmitted == null
          ? TextInputAction.next
          : TextInputAction.done,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        counterText: '',
        filled: true,
        fillColor: widget.highlight
            ? theme.colorScheme.primaryContainer.withValues(alpha: 0.6)
            : theme.colorScheme.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        prefixIcon: widget.prefixIcon == null
            ? null
            : Icon(
                widget.prefixIcon,
                size: 20,
                color: theme.colorScheme.onSurfaceVariant,
              ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: widget.invalid
                ? theme.colorScheme.error
                : theme.colorScheme.primary,
            width: 1.5,
          ),
        ),
        suffixIcon: widget.password
            ? IconButton(
                tooltip: context.tr(
                  _visible ? 'Hide password' : 'Show password',
                ),
                onPressed: widget.enabled
                    ? () => setState(() => _visible = !_visible)
                    : null,
                icon: _visible
                    ? const Icon(Icons.visibility_off_outlined, size: 19)
                    : SvgPicture.asset('assets/figma/eye.svg'),
              )
            : null,
      ),
    );
  }
}
