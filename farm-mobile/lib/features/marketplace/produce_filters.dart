import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../shared/widgets/kaksekar_brand.dart';

class ProduceFilters {
  const ProduceFilters({
    this.minPrice,
    this.maxPrice,
    this.minQty,
    this.sort = 'newest',
    this.availableOnly = false,
  });

  final double? minPrice;
  final double? maxPrice;
  final double? minQty;
  final String sort;
  final bool availableOnly;

  bool get hasActive =>
      minPrice != null ||
      maxPrice != null ||
      minQty != null ||
      availableOnly ||
      sort != 'newest';
}

class ProduceFilterSheet extends StatefulWidget {
  const ProduceFilterSheet({super.key, required this.initial});

  final ProduceFilters initial;

  @override
  State<ProduceFilterSheet> createState() => _ProduceFilterSheetState();
}

class _ProduceFilterSheetState extends State<ProduceFilterSheet> {
  final _form = GlobalKey<FormState>();
  late double? _minPrice = widget.initial.minPrice;
  late double? _maxPrice = widget.initial.maxPrice;
  late double? _minQty = widget.initial.minQty;
  late String _sort = widget.initial.sort;
  late bool _availableOnly = widget.initial.availableOnly;

  Widget _numberField(
    String label,
    double? value,
    ValueChanged<double?> onSaved,
  ) => TextFormField(
    initialValue: value?.toString(),
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(labelText: context.tr(label)),
    validator: (text) {
      if (text == null || text.trim().isEmpty) return null;
      final number = double.tryParse(text.trim());
      return number != null && number.isFinite && number >= 0
          ? null
          : context.tr('Enter a valid non-negative number.');
    },
    onSaved: (text) => onSaved(double.tryParse(text?.trim() ?? '')),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KaksekarHeading(
                context.tr('Filter produce'),
                context.tr('Narrow results to what you need.'),
              ),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _numberField(
                      'Minimum price',
                      _minPrice,
                      (value) => _minPrice = value,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _numberField(
                      'Maximum price',
                      _maxPrice,
                      (value) => _maxPrice = value,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _numberField(
                'Minimum available quantity',
                _minQty,
                (value) => _minQty = value,
              ),
              const SizedBox(height: 12),
              Card(
                child: SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 2,
                  ),
                  title: Text(
                    context.tr('In stock'),
                    style: theme.textTheme.titleSmall,
                  ),
                  value: _availableOnly,
                  onChanged: (value) => setState(() => _availableOnly = value),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                context.tr('Sort by'),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: KaksekarCover.background,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (key, label) in const [
                    ('newest', 'Most recent'),
                    ('asc', 'Oldest first'),
                    ('price', 'Highest price first'),
                  ])
                    ChoiceChip(
                      label: Text(context.tr(label)),
                      selected: _sort == key,
                      onSelected: (_) => setState(() => _sort = key),
                    ),
                ],
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () =>
                          Navigator.pop(context, const ProduceFilters()),
                      child: Text(context.tr('Reset filters')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        final form = _form.currentState!;
                        if (!form.validate()) return;
                        form.save();
                        final min = _minPrice;
                        final max = _maxPrice;
                        if (min != null && max != null && min > max) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                context.tr(
                                  'Maximum price must be at least the minimum price.',
                                ),
                              ),
                            ),
                          );
                          return;
                        }
                        Navigator.pop(
                          context,
                          ProduceFilters(
                            minPrice: min,
                            maxPrice: max,
                            minQty: _minQty,
                            sort: _sort,
                            availableOnly: _availableOnly,
                          ),
                        );
                      },
                      child: Text(context.tr('Apply filters')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
