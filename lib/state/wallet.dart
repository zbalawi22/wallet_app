import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../data/local_store.dart';
import '../models/entry.dart';
import '../models/goal.dart';

enum WalletStatus { loading, ready, failed }

typedef CategoryTotal = ({String category, double amount});

/// The app's state: income settings, entries and goals, saved on every change.
class Wallet extends ChangeNotifier {
  Wallet({
    LocalStore store = const LocalStore(),
    DateTime Function() now = DateTime.now,
  }) : _store = store,
       _now = now;

  static const _incomeKey = 'income';
  static const _savingsTargetKey = 'target';
  static const _entriesKey = 'entries';
  static const _goalsKey = 'goals';

  final LocalStore _store;
  final DateTime Function() _now;

  WalletStatus _status = WalletStatus.loading;
  double _income = 0;
  double _savingsTarget = 0;
  List<Entry> _entries = const [];
  List<Goal> _goals = const [];

  WalletStatus get status => _status;
  double get income => _income;
  double get savingsTarget => _savingsTarget;
  List<Goal> get goals => _goals;

  bool get needsSetup => _income <= 0;
  bool get hasSavingsTarget => _savingsTarget > 0;

  /// This month's entries, newest first.
  List<Entry> get monthlyEntries {
    final now = _now();
    return _entries
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  double get earned => _income + _monthlyTotal(EntryKind.income);
  double get spent => _monthlyTotal(EntryKind.expense);
  double get balance => earned - spent;

  /// The share of this month's income that is still unspent, from 0 to 1.
  double get savingsRate => _fraction(balance, earned);

  /// Progress towards the monthly savings target, from 0 to 1.
  double get savingsProgress => _fraction(balance, _savingsTarget);

  /// This month's expenses per category, largest first.
  List<CategoryTotal> get expensesByCategory {
    final totals = <String, double>{};
    for (final entry in monthlyEntries) {
      if (entry.kind != EntryKind.expense) continue;
      totals[entry.category] = (totals[entry.category] ?? 0) + entry.amount;
    }
    return [
      for (final MapEntry(:key, :value) in totals.entries)
        (category: key, amount: value),
    ]..sort((a, b) => b.amount.compareTo(a.amount));
  }

  Future<void> load() async {
    _status = WalletStatus.loading;
    notifyListeners();
    try {
      _income = await _readDouble(_incomeKey);
      _savingsTarget = await _readDouble(_savingsTargetKey);
      _entries = await _readList(_entriesKey, Entry.fromJson);
      _goals = await _readList(_goalsKey, Goal.fromJson);
      _status = WalletStatus.ready;
    } catch (error, stackTrace) {
      // Unreadable data is left untouched in storage so it isn't lost.
      debugPrint('Could not load the wallet: $error\n$stackTrace');
      _status = WalletStatus.failed;
    }
    notifyListeners();
  }

  Future<void> updateSettings({
    required double income,
    required double savingsTarget,
  }) {
    _income = income;
    _savingsTarget = savingsTarget;
    return _commit();
  }

  Future<void> addEntry({
    required String title,
    required double amount,
    required DateTime date,
    required String category,
    required EntryKind kind,
  }) {
    _entries = [
      ..._entries,
      Entry(
        id: _newId(),
        title: title,
        amount: amount,
        date: date,
        category: category,
        kind: kind,
      ),
    ];
    return _commit();
  }

  Future<void> removeEntry(String id) {
    _entries = _entries.where((e) => e.id != id).toList();
    return _commit();
  }

  Future<void> addGoal({required String name, required double target}) {
    _goals = [..._goals, Goal(id: _newId(), name: name, target: target)];
    return _commit();
  }

  Future<void> fundGoal(String id, double amount) {
    _goals = [
      for (final goal in _goals) goal.id == id ? goal.fund(amount) : goal,
    ];
    return _commit();
  }

  double _monthlyTotal(EntryKind kind) => monthlyEntries
      .where((e) => e.kind == kind)
      .fold(0, (total, e) => total + e.amount);

  static double _fraction(double part, double whole) =>
      whole <= 0 ? 0 : (part / whole).clamp(0.0, 1.0);

  String _newId() => _now().microsecondsSinceEpoch.toString();

  Future<void> _commit() {
    notifyListeners();
    return _save();
  }

  Future<void> _save() async {
    await _store.write(_incomeKey, _income.toString());
    await _store.write(_savingsTargetKey, _savingsTarget.toString());
    await _store.write(_entriesKey, jsonEncode(_entries));
    await _store.write(_goalsKey, jsonEncode(_goals));
  }

  Future<double> _readDouble(String key) async =>
      double.tryParse(await _store.read(key) ?? '') ?? 0;

  Future<List<T>> _readList<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final items = jsonDecode(await _store.read(key) ?? '[]') as List;
    return [for (final item in items) fromJson(item as Map<String, dynamic>)];
  }
}
