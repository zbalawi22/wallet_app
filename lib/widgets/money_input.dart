import 'package:flutter/material.dart';

import '../core/formatters.dart';

/// A validated amount field. Read its value with [parseAmount].
class MoneyInput extends StatelessWidget {
  const MoneyInput({
    super.key,
    required this.controller,
    required this.label,
    this.optional = false,
  });

  final TextEditingController controller;
  final String label;

  /// Whether the field may be left empty or set to zero.
  final bool optional;

  String? _validate(String? text) {
    if (optional && (text ?? '').trim().isEmpty) return null;
    final amount = parseAmount(text);
    final isValid = amount != null && (optional || amount > 0);
    return isValid ? null : 'أدخل مبلغًا صحيحًا';
  }

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    validator: _validate,
    decoration: InputDecoration(
      labelText: label,
      suffixText: currency,
      border: const OutlineInputBorder(),
    ),
  );
}
