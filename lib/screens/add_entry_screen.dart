import 'package:flutter/material.dart';

import '../core/categories.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/entry.dart';
import '../state/wallet_scope.dart';
import '../widgets/money_input.dart';
import '../widgets/submit_button.dart';

class AddEntryScreen extends StatefulWidget {
  const AddEntryScreen({super.key});

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _amount = TextEditingController();
  EntryKind _kind = EntryKind.expense;
  String _category = categoryIcons.keys.first;
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    await WalletScope.read(context).addEntry(
      title: _title.text.trim(),
      amount: parseAmount(_amount.text)!,
      date: _date,
      category: _category,
      kind: _kind,
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('إضافة عملية')),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          SegmentedButton<EntryKind>(
            segments: const [
              ButtonSegment(value: EntryKind.expense, label: Text('مصروف')),
              ButtonSegment(value: EntryKind.income, label: Text('دخل')),
            ],
            selected: {_kind},
            onSelectionChanged: (kinds) => setState(() => _kind = kinds.first),
          ),
          const SizedBox(height: 22),
          MoneyInput(controller: _amount, label: 'المبلغ'),
          const SizedBox(height: 14),
          TextFormField(
            controller: _title,
            decoration: const InputDecoration(
              labelText: 'الوصف',
              hintText: 'مثال: غداء مع الأصدقاء',
              border: OutlineInputBorder(),
            ),
            validator: (text) =>
                (text ?? '').trim().isEmpty ? 'أدخل وصفًا للعملية' : null,
          ),
          const SizedBox(height: 20),
          const Text('التصنيف', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final category in categoryIcons.keys)
                ChoiceChip(
                  label: Text(category),
                  selected: _category == category,
                  onSelected: (_) => setState(() => _category = category),
                ),
            ],
          ),
          const SizedBox(height: 14),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.calendar_today_outlined),
            title: const Text('التاريخ'),
            subtitle: Text(formatDate(_date)),
            trailing: const Icon(Icons.chevron_right),
            onTap: _pickDate,
          ),
          const SizedBox(height: 20),
          SubmitButton(
            style: primaryButtonStyle,
            onSubmit: _save,
            label: _kind == EntryKind.expense ? 'حفظ المصروف' : 'حفظ الدخل',
          ),
        ],
      ),
    ),
  );
}
