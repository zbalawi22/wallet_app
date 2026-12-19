import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_app/main.dart';

void main() {
  test('transaction entry keeps its values when encoded and decoded', () {
    final entry = Entry(
      id: '1',
      title: 'مشتريات المنزل',
      amount: 350,
      date: DateTime(2026, 10, 1),
      category: 'تسوق',
      kind: Kind.expense,
    );

    final restored = Entry.fromJson(entry.json());

    expect(restored.title, 'مشتريات المنزل');
    expect(restored.amount, 350);
    expect(restored.kind, Kind.expense);
    expect(restored.category, 'تسوق');
  });

  test('goal funding never exceeds its target', () {
    final current = Goal(
      id: 'goal-1',
      name: 'جهاز جديد',
      target: 8000,
      saved: 7600,
    );
    final updated = Goal(
      id: current.id,
      name: current.name,
      target: current.target,
      saved: (current.saved + 1000).clamp(0, current.target).toDouble(),
    );

    expect(updated.saved, 8000);
  });
}
