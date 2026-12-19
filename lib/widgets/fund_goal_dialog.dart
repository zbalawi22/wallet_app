import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../models/goal.dart';
import '../state/wallet_scope.dart';
import 'money_input.dart';
import 'submit_button.dart';

class FundGoalDialog extends StatefulWidget {
  const FundGoalDialog({super.key, required this.goal});

  final Goal goal;

  @override
  State<FundGoalDialog> createState() => _FundGoalDialogState();
}

class _FundGoalDialogState extends State<FundGoalDialog> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final wallet = WalletScope.read(context);
    await wallet.fundGoal(widget.goal.id, parseAmount(_amount.text)!);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('إضافة إلى ${widget.goal.name}'),
    content: Form(
      key: _form,
      child: MoneyInput(controller: _amount, label: 'المبلغ'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('إلغاء'),
      ),
      SubmitButton(onSubmit: _save, label: 'حفظ'),
    ],
  );
}
