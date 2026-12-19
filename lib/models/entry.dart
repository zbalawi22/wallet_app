enum EntryKind { expense, income }

/// A single income or expense record.
class Entry {
  const Entry({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
    required this.kind,
  });

  factory Entry.fromJson(Map<String, dynamic> json) => Entry(
    id: json['id'] as String,
    title: json['title'] as String,
    amount: (json['amount'] as num).toDouble(),
    date: DateTime.parse(json['date'] as String),
    category: json['category'] as String,
    kind: json['kind'] == EntryKind.income.name
        ? EntryKind.income
        : EntryKind.expense,
  );

  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final String category;
  final EntryKind kind;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'amount': amount,
    'date': date.toIso8601String(),
    'category': category,
    'kind': kind.name,
  };
}
