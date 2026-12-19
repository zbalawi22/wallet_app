import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme.dart';
import '../state/wallet_scope.dart';
import '../widgets/money_input.dart';
import '../widgets/submit_button.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _form = GlobalKey<FormState>();
  final _income = TextEditingController();
  final _savingsTarget = TextEditingController();

  @override
  void dispose() {
    _income.dispose();
    _savingsTarget.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    await WalletScope.read(context).updateSettings(
      income: parseAmount(_income.text)!,
      savingsTarget: parseAmount(_savingsTarget.text) ?? 0,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Form(
        key: _form,
        // Fills the screen, and scrolls when the keyboard leaves less room.
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: _buildContent(),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildContent() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Spacer(),
      const _Logo(),
      const SizedBox(height: 26),
      const Text(
        'لنبدأ بمحفظتك',
        style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 8),
      const Text(
        'أدخل دخلك وهدف ادخارك لنرتّب مصاريفك ونحسب المتبقي.',
        style: TextStyle(color: Colors.black54),
      ),
      const SizedBox(height: 28),
      MoneyInput(controller: _income, label: 'الدخل الشهري'),
      const SizedBox(height: 14),
      MoneyInput(
        controller: _savingsTarget,
        label: 'هدف الادخار الشهري (اختياري)',
        optional: true,
      ),
      const Spacer(),
      const SizedBox(height: 24),
      SubmitButton(
        style: primaryButtonStyle,
        onSubmit: _submit,
        label: 'دخول إلى محفظتي',
      ),
    ],
  );
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) => Container(
    height: 82,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: AppColors.green,
      borderRadius: BorderRadius.circular(28),
    ),
    child: const Icon(
      Icons.account_balance_wallet_rounded,
      color: Colors.white,
      size: 42,
    ),
  );
}
