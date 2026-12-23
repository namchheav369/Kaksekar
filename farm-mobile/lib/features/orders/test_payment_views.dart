import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../shared/widgets/kaksekar_brand.dart';

Future<(String, double)?> collectTestReport(
  BuildContext context,
  String order,
  String reference,
  double amount,
  String currency, {
  bool demo = false,
}) async {
  final key = GlobalKey<FormState>();
  var ref = reference;
  var entered = amount.toString();
  return showDialog<(String, double)>(
    context: context,
    builder: (c) => AlertDialog(
      scrollable: true,
      title: Text(c.tr('Report TEST payment')),
      content: Form(
        key: key,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '$order · $currency $amount',
              style: Theme.of(c).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            TextFormField(
              initialValue: reference,
              decoration: InputDecoration(labelText: c.tr('Reference')),
              onChanged: (v) => ref = v.trim(),
              validator: (v) => v == null || v.trim().isEmpty
                  ? c.tr('Enter a TEST reference.')
                  : null,
            ),
            if (!demo) ...[
              const SizedBox(height: 12),
              TextFormField(
                initialValue: entered,
                onChanged: (v) => entered = v.trim(),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: c.tr('Amount'),
                  suffixText: currency,
                ),
                validator: (v) {
                  final n = double.tryParse(v ?? '');
                  return n == null || !n.isFinite || n <= 0
                      ? c.tr('Enter a valid amount.')
                      : null;
                },
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c),
          child: Text(c.tr('Back')),
        ),
        FilledButton(
          onPressed: () async {
            if (!key.currentState!.validate()) return;
            FocusScope.of(c).unfocus();
            final approved = await showModalBottomSheet<bool>(
              context: c,
              showDragHandle: true,
              isScrollControlled: true,
              useSafeArea: true,
              constraints: const BoxConstraints(maxWidth: 480),
              builder: (sheet) => SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      KaksekarHeading(
                        sheet.tr('Submit this TEST payment report?'),
                        '$order · $currency $entered · $ref',
                      ),
                      const SizedBox(height: 16),
                      KaksekarNoticeCard(
                        icon: Icons.science_outlined,
                        body: sheet.tr(
                          'Your report does not complete the order.',
                        ),
                        tone: KaksekarTone.warning,
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: () => Navigator.pop(sheet, true),
                        child: Text(sheet.tr('Confirm report')),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: () => Navigator.pop(sheet, false),
                        child: Text(sheet.tr('Edit report')),
                      ),
                    ],
                  ),
                ),
              ),
            );
            if (approved == true && c.mounted) {
              Navigator.pop(c, (ref, double.parse(entered)));
            }
          },
          child: Text(c.tr('Continue')),
        ),
      ],
    ),
  );
}

void showTestReceipt(
  BuildContext context,
  String order,
  Map<String, String> details,
) {
  Navigator.push<void>(
    context,
    MaterialPageRoute(
      builder: (c) {
        final theme = Theme.of(c);
        final entries = details.entries.toList();
        return Scaffold(
          appBar: AppBar(),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    KaksekarHeading(c.tr('TEST transaction receipt'), order),
                    const SizedBox(height: 14),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: KaksekarStatusLabel(
                        c.tr('TEST ONLY'),
                        tone: KaksekarTone.warning,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Column(
                        children: [
                          for (var i = 0; i < entries.length; i++) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      c.tr(entries[i].key),
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      entries[i].value,
                                      textAlign: TextAlign.end,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            color:
                                                entries[i].key == 'Final total'
                                                ? theme.colorScheme.primary
                                                : theme.colorScheme.onSurface,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (i < entries.length - 1)
                              const Divider(height: 1),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    KaksekarNoticeCard(
                      icon: Icons.science_outlined,
                      body: c.tr(
                        'TEST only. This is not proof of a real payment.',
                      ),
                      tone: KaksekarTone.warning,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
