const currency = 'ج.م';

/// Formats [value] without decimals when it is whole, otherwise with two.
String formatNumber(double value) {
  final text = value.toStringAsFixed(2);
  // Sums of decimals can end up a hair away from zero, on either side.
  if (text == '-0.00') return '0';
  return text.endsWith('.00') ? text.substring(0, text.length - 3) : text;
}

String formatMoney(double value) => '${formatNumber(value)} $currency';

String formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';

String formatPercent(double fraction) => '${(fraction * 100).round()}%';

final _plainNumber = RegExp(r'^(\d+\.?\d*|\.\d+)$');
final _groupedNumber = RegExp(r'^\d{1,3}(,\d{3})+(\.\d*)?$');

/// Parses a non-negative amount typed by the user.
///
/// Accepts Western, Arabic-Indic (٠-٩) and Persian (۰-۹) digits, with the
/// matching decimal and thousands separators. Returns null for anything else.
double? parseAmount(String? text) {
  final normalized = _toWesternDigits((text ?? '').trim());
  if (!_plainNumber.hasMatch(normalized) &&
      !_groupedNumber.hasMatch(normalized)) {
    return null;
  }
  final value = double.tryParse(normalized.replaceAll(',', ''));
  return value != null && value.isFinite ? value : null;
}

String _toWesternDigits(String text) {
  const arabicZero = 0x0660, persianZero = 0x06F0;
  final result = StringBuffer();
  for (final rune in text.runes) {
    if (rune >= arabicZero && rune <= arabicZero + 9) {
      result.write(rune - arabicZero);
    } else if (rune >= persianZero && rune <= persianZero + 9) {
      result.write(rune - persianZero);
    } else {
      result.writeCharCode(rune);
    }
  }
  return result.toString().replaceAll('٫', '.').replaceAll('٬', ',');
}
