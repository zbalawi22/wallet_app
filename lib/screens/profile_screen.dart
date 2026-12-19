import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme.dart';
import '../state/wallet_scope.dart';
import '../widgets/screen_header.dart';
import '../widgets/settings_dialog.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wallet = WalletScope.of(context);
    void editSettings() => showDialog<void>(
      context: context,
      builder: (_) => const SettingsDialog(),
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
      children: [
        const ScreenHeader(
          title: 'حسابي',
          subtitle: 'إعدادات المحفظة الخاصة بك',
        ),
        const Card(
          elevation: 0,
          color: Colors.white,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.softGreen,
              foregroundColor: AppColors.green,
              child: Icon(Icons.person),
            ),
            title: Text('مستخدم محفظتي'),
            subtitle: Text('جنيه مصري'),
          ),
        ),
        const SizedBox(height: 18),
        const Text('المحفظة', style: TextStyle(fontWeight: FontWeight.bold)),
        Card(
          elevation: 0,
          color: Colors.white,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.account_balance_outlined),
                title: const Text('الدخل الشهري'),
                subtitle: Text(formatMoney(wallet.income)),
                trailing: const Icon(Icons.chevron_right),
                onTap: editSettings,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.savings_outlined),
                title: const Text('هدف الادخار الشهري'),
                subtitle: Text(
                  wallet.hasSavingsTarget
                      ? formatMoney(wallet.savingsTarget)
                      : 'غير محدد',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: editSettings,
              ),
              const Divider(height: 1),
              const ListTile(
                leading: Icon(Icons.category_outlined),
                title: Text('التصنيفات'),
                subtitle: Text('طعام، تنقل، فواتير، ترفيه وغيرها'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
