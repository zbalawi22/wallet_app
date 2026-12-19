import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme.dart';
import '../state/wallet.dart';
import '../state/wallet_scope.dart';
import '../widgets/empty_state.dart';
import '../widgets/entry_tile.dart';
import '../widgets/money_text.dart';
import '../widgets/progress_bar.dart';
import '../widgets/screen_header.dart';
import '../widgets/section_title.dart';
import 'goals_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _recentEntriesCount = 4;

  @override
  Widget build(BuildContext context) {
    final wallet = WalletScope.of(context);
    final recentEntries = wallet.monthlyEntries.take(_recentEntriesCount);
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 100),
      children: [
        const ScreenHeader(title: 'مرحبًا بك', subtitle: 'محفظتي'),
        _BalanceCard(wallet: wallet),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                label: 'الدخل',
                value: wallet.earned,
                color: AppColors.green,
                icon: Icons.south_west,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                label: 'المصروف',
                value: wallet.spent,
                color: AppColors.red,
                icon: Icons.north_east,
              ),
            ),
          ],
        ),
        SectionTitle(
          title: 'هدف الادخار',
          action: TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const GoalsScreen()),
            ),
            child: const Text('الأهداف'),
          ),
        ),
        _SavingsCard(wallet: wallet),
        const SectionTitle(title: 'أحدث العمليات'),
        if (recentEntries.isEmpty)
          const EmptyState(
            icon: Icons.receipt_long,
            text: 'لم تسجل أي عملية هذا الشهر.',
          )
        else
          for (final entry in recentEntries) EntryTile(entry: entry),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.wallet});

  final Wallet wallet;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppColors.green,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'المتبقي هذا الشهر',
          style: TextStyle(color: Colors.white70),
        ),
        const SizedBox(height: 7),
        MoneyText(
          wallet.balance,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'نسبة الادخار',
                style: TextStyle(color: Colors.white70),
              ),
            ),
            Text(
              formatPercent(wallet.savingsRate),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ProgressBar(
          value: wallet.savingsRate,
          color: Colors.white,
          trackColor: Colors.white24,
        ),
      ],
    ),
  );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final double value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    color: Colors.white,
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 19),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(color: Colors.black54, fontSize: 12),
          ),
          MoneyText(
            value,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    ),
  );
}

class _SavingsCard extends StatelessWidget {
  const _SavingsCard({required this.wallet});

  final Wallet wallet;

  @override
  Widget build(BuildContext context) {
    final target = wallet.savingsTarget;
    final progress = wallet.savingsProgress;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.softGreen,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  wallet.hasSavingsTarget
                      ? 'هدفك: ${formatMoney(target)}'
                      : 'لم تحدد هدفًا بعد',
                ),
              ),
              Text(
                formatPercent(progress),
                style: const TextStyle(
                  color: AppColors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          ProgressBar(value: progress, trackColor: AppColors.softGreenTrack),
          const SizedBox(height: 7),
          Text(
            wallet.hasSavingsTarget
                ? '${formatMoney(target * progress)} من هدفك'
                : 'يمكنك تحديد هدف من حسابي.',
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
