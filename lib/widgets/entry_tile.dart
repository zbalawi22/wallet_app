import 'package:flutter/material.dart';

import '../core/categories.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/entry.dart';

class EntryTile extends StatelessWidget {
  const EntryTile({super.key, required this.entry});

  final Entry entry;

  @override
  Widget build(BuildContext context) {
    final isExpense = entry.kind == EntryKind.expense;
    final color = isExpense ? AppColors.red : AppColors.green;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 5),
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: .12),
        foregroundColor: color,
        child: Icon(iconForCategory(entry.category)),
      ),
      title: Text(
        entry.title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text('${entry.category} · ${formatDate(entry.date)}'),
      trailing: Text(
        '${isExpense ? '−' : '+'} ${formatMoney(entry.amount)}',
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }
}
