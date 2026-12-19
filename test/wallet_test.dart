import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_app/models/entry.dart';
import 'package:wallet_app/state/wallet.dart';

import 'support/fake_store.dart';

void main() {
  late FakeStore store;
  late DateTime now;
  late Wallet wallet;

  Wallet newWallet() => Wallet(
    store: store,
    // Moves forward on every call so that each record gets its own id.
    now: () => now = now.add(const Duration(milliseconds: 1)),
  );

  Future<void> add(
    double amount, {
    EntryKind kind = EntryKind.expense,
    String category = 'طعام',
    DateTime? date,
  }) => wallet.addEntry(
    title: 'عملية',
    amount: amount,
    date: date ?? now,
    category: category,
    kind: kind,
  );

  setUp(() async {
    store = FakeStore();
    now = DateTime(2026, 10, 15);
    wallet = newWallet();
    await wallet.load();
    await wallet.updateSettings(income: 10000, savingsTarget: 4000);
  });

  test('a new wallet needs setup until income is set', () async {
    store = FakeStore();
    final fresh = newWallet();
    await fresh.load();
    expect(fresh.status, WalletStatus.ready);
    expect(fresh.needsSetup, isTrue);
    await fresh.updateSettings(income: 1, savingsTarget: 0);
    expect(fresh.needsSetup, isFalse);
  });

  test('totals include income, expenses and the savings rate', () async {
    await add(2000, kind: EntryKind.income);
    await add(3000);
    expect(wallet.earned, 12000);
    expect(wallet.spent, 3000);
    expect(wallet.balance, 9000);
    expect(wallet.savingsRate, 0.75);
    expect(wallet.savingsProgress, 1);
  });

  test(
    'overspending gives a negative balance but no negative progress',
    () async {
      await add(15000);
      expect(wallet.balance, -5000);
      expect(wallet.savingsRate, 0);
      expect(wallet.savingsProgress, 0);
    },
  );

  test('a negative target saved by an older version is ignored', () async {
    store.values['target'] = '-5.0';
    await wallet.load();
    expect(wallet.hasSavingsTarget, isFalse);
    expect(wallet.savingsProgress, 0);
  });

  test('only this month counts, newest first', () async {
    await add(1, date: DateTime(2026, 10, 1));
    await add(2, date: DateTime(2026, 10, 9));
    await add(4, date: DateTime(2026, 9, 30));
    await add(8, date: DateTime(2025, 10, 9));
    expect(wallet.monthlyEntries.map((e) => e.amount), [2, 1]);
    expect(wallet.spent, 3);
  });

  test('expenses are grouped by category, largest first', () async {
    await add(100);
    await add(300, category: 'تسوق');
    await add(50);
    await add(999, kind: EntryKind.income);
    expect(wallet.expensesByCategory, [
      (category: 'تسوق', amount: 300.0),
      (category: 'طعام', amount: 150.0),
    ]);
  });

  test('removing an entry leaves the others', () async {
    await add(10);
    await add(20);
    await wallet.removeEntry(
      wallet.monthlyEntries.firstWhere((e) => e.amount == 10).id,
    );
    expect(wallet.monthlyEntries.single.amount, 20);
  });

  test('funding changes only its goal and stops at the target', () async {
    await wallet.addGoal(name: 'جهاز', target: 8000);
    await wallet.addGoal(name: 'سفر', target: 5000);
    final id = wallet.goals.first.id;
    await wallet.fundGoal(id, 7600);
    expect(wallet.goals.first.progress, 0.95);
    await wallet.fundGoal(id, 1000);
    expect(wallet.goals.map((g) => g.saved), [8000, 0]);
  });

  test('everything is restored after a restart', () async {
    await add(350.5, category: 'تسوق', date: DateTime(2026, 10, 3));
    await wallet.addGoal(name: 'سفر', target: 5000);
    await wallet.fundGoal(wallet.goals.single.id, 1200);

    final restored = newWallet();
    await restored.load();

    expect(restored.income, 10000);
    expect(restored.savingsTarget, 4000);
    expect(
      restored.monthlyEntries.single.toJson(),
      wallet.monthlyEntries.single.toJson(),
    );
    expect(restored.goals.single.toJson(), wallet.goals.single.toJson());
  });

  test('reads data in the format saved by version 1.0.0', () async {
    store = FakeStore({
      'income': '9000.0',
      'target': '1000.0',
      'entries': jsonEncode([
        {
          'id': '1',
          'title': 'غداء',
          'amount': 120.0,
          'date': '2026-10-02T13:00:00.000',
          'category': 'طعام',
          'kind': 'expense',
        },
      ]),
      'goals': jsonEncode([
        {'id': '2', 'name': 'سفر', 'target': 500.0, 'saved': 50.0},
      ]),
    });
    final old = newWallet();
    await old.load();
    expect(old.balance, 8880);
    expect(old.goals.single.progress, 0.1);
  });

  test('corrupted data reports a failure and is not overwritten', () async {
    store.values['entries'] = '{broken';
    await wallet.load();
    expect(wallet.status, WalletStatus.failed);
    expect(store.values['entries'], '{broken');

    store.values['entries'] = '[]';
    await wallet.load();
    expect(wallet.status, WalletStatus.ready);
  });
}
