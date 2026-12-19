import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../state/wallet_scope.dart';
import 'money_input.dart';
import 'submit_button.dart';

class NewGoalSheet extends StatefulWidget {
  const NewGoalSheet({super.key});

  @override
  State<NewGoalSheet> createState() => _NewGoalSheetState();
}

class _NewGoalSheetState extends State<NewGoalSheet> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _target = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final wallet = WalletScope.read(context);
    await wallet.addGoal(
      name: _name.text.trim(),
      target: parseAmount(_target.text)!,
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      22,
      20,
      MediaQuery.viewInsetsOf(context).bottom + 22,
    ),
    child: Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'هدف ادخار جديد',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          TextFormField(
            controller: _name,
            decoration: const InputDecoration(
              labelText: 'اسم الهدف',
              border: OutlineInputBorder(),
            ),
            validator: (text) =>
                (text ?? '').trim().isEmpty ? 'أدخل اسمًا للهدف' : null,
          ),
          const SizedBox(height: 12),
          MoneyInput(controller: _target, label: 'المبلغ المطلوب'),
          const SizedBox(height: 14),
          SubmitButton(onSubmit: _save, label: 'حفظ الهدف'),
        ],
      ),
    ),
  );
}
