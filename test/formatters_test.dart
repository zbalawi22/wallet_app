import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_app/core/formatters.dart';

void main() {
  group('parseAmount', () {
    const valid = {
      '500': 500.0,
      ' 12.5 ': 12.5,
      '0': 0.0,
      '.5': 0.5,
      '٥٠٠': 500.0,
      '١٢٫٥': 12.5,
      '۱۲۳': 123.0,
      '1,500': 1500.0,
      '١٬٥٠٠٫٢٥': 1500.25,
    };
    valid.forEach((text, amount) {
      test('reads "$text"', () => expect(parseAmount(text), amount));
    });

    final invalid = [
      null,
      '',
      'abc',
      '-5',
      '.',
      '1.2.3',
      '12,5',
      'NaN',
      'Infinity',
      '9' * 400,
    ];
    for (final text in invalid) {
      test('rejects ${text ?? 'null'}', () => expect(parseAmount(text), null));
    }
  });

  test('money shows decimals only when needed', () {
    expect(formatMoney(350), '350 ج.م');
    expect(formatMoney(12.5), '12.50 ج.م');
    expect(formatMoney(-1250), '-1250 ج.م');
  });

  test('money hides floating point leftovers', () {
    expect(formatMoney(100.3 - 100.1 - 0.2), '0 ج.م');
    expect(formatMoney(0.3 - 0.1 - 0.2), '0 ج.م');
  });
}
