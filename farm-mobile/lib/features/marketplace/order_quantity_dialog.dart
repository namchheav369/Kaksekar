import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';

Future<double?> showOrderQuantityDialog(
  BuildContext context,
  String name,
  String unit,
  double stock,
  double initial,
) async {
  return showModalBottomSheet<double>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 480),
    builder: (_) => _QuantitySheet(name, unit, stock, initial),
  );
}

class _QuantitySheet extends StatefulWidget {
  const _QuantitySheet(this.name, this.unit, this.stock, this.initial);
  final String name, unit;
  final double stock, initial;
  @override
  State<_QuantitySheet> createState() => _QuantitySheetState();
}

class _QuantitySheetState extends State<_QuantitySheet> {
  late final field = TextEditingController(
    text: widget.initial.toString().replaceFirst(RegExp(r'\.0$'), ''),
  );
  @override
  void dispose() {
    field.dispose();
    super.dispose();
  }

  final form = GlobalKey<FormState>();
  @override
  Widget build(BuildContext c) {
    final theme = Theme.of(c);
    final name = widget.name, unit = widget.unit, stock = widget.stock;
    String formatQty(double value) => value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(2);
    void setQty(double value) {
      field.text = formatQty(value.clamp(0.01, stock));
      form.currentState?.validate();
      setState(() {});
    }

    void step(int delta) {
      final current = double.tryParse(field.text);
      if (current == null || !current.isFinite) return;
      setQty(current + delta);
    }

    final presets = [1.0, 2.0, 5.0, 10.0].where((p) => p <= stock).toList();

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          20 + MediaQuery.viewInsetsOf(c).bottom,
        ),
        child: Form(
          key: form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                c.tr('Choose order quantity'),
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                '$name · ${c.tr('Stock: {quantity}', {'quantity': '${formatQty(stock)} $unit'})}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 52,
                    height: 52,
                    child: IconButton.filledTonal(
                      tooltip: c.tr('Reduce'),
                      onPressed: () => step(-1),
                      style: IconButton.styleFrom(
                        backgroundColor: theme.colorScheme.primaryContainer,
                        foregroundColor: theme.colorScheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.remove_rounded),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: field,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: c.tr('Quantity ({unit})', {'unit': unit}),
                        errorMaxLines: 3,
                      ),
                      validator: (value) {
                        final n = double.tryParse(value?.trim() ?? '');
                        if (n == null || !n.isFinite || n < 0.01) {
                          return c.tr('Invalid quantity');
                        }
                        if (n > stock) return c.tr('Not enough stock');
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 52,
                    height: 52,
                    child: IconButton.filledTonal(
                      tooltip: c.tr('Add'),
                      onPressed: () => step(1),
                      style: IconButton.styleFrom(
                        backgroundColor: theme.colorScheme.primaryContainer,
                        foregroundColor: theme.colorScheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ),
                ],
              ),
              if (presets.isNotEmpty) ...[
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final preset in presets)
                      ActionChip(
                        label: Text('${formatQty(preset)} $unit'),
                        onPressed: () => setQty(preset),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 22),
              FilledButton(
                onPressed: () {
                  if (form.currentState!.validate()) {
                    Navigator.pop(c, double.parse(field.text.trim()));
                  }
                },
                child: Text(c.tr('Continue')),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.pop(c),
                child: Text(c.tr('Cancel')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
