import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../state/wallet_scope.dart';
import 'money_input.dart';
import 'submit_button.dart';

/// Edits the monthly income and savings target.
class SettingsDialog extends StatefulWidget {
  const SettingsDialog({super.key});

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _income;
  late final TextEditingController _savingsTarget;

  @override
  void initState() {
    super.initState();
    final wallet = WalletScope.read(context);
    _income = TextEditingController(text: formatNumber(wallet.income));
    _savingsTarget = TextEditingController(
      text: wallet.hasSavingsTarget ? formatNumber(wallet.savingsTarget) : '',
    );
  }

  @override
  void dispose() {
    _income.dispose();
    _savingsTarget.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    await WalletScope.read(context).updateSettings(
      income: parseAmount(_income.text)!,
      savingsTarget: parseAmount(_savingsTarget.text) ?? 0,
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('إعدادات الدخل'),
    scrollable: true,
    content: Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MoneyInput(controller: _income, label: 'الدخل الشهري'),
          const SizedBox(height: 12),
          MoneyInput(
            controller: _savingsTarget,
            label: 'هدف الادخار',
            optional: true,
          ),
        ],
      ),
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
