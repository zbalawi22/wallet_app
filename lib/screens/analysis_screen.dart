import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme.dart';
import '../state/wallet.dart';
import '../state/wallet_scope.dart';
import '../widgets/empty_state.dart';
import '../widgets/progress_bar.dart';
import '../widgets/screen_header.dart';

class AnalysisScreen extends StatelessWidget {
  const AnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wallet = WalletScope.of(context);
    final totals = wallet.expensesByCategory;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 30),
      children: [
        const ScreenHeader(
          title: 'التحليل المالي',
          subtitle: 'ملخص مصاريفك هذا الشهر',
        ),
        if (totals.isEmpty)
          const EmptyState(
            icon: Icons.insights_outlined,
            text: 'أضف مصروفات لتظهر تحليلاتك هنا.',
          )
        else ...[
          _BreakdownCard(totals: totals, spent: wallet.spent),
          const SizedBox(height: 16),
          _TipCard(largest: totals.first, earned: wallet.earned),
        ],
      ],
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({required this.totals, required this.spent});

  final List<CategoryTotal> totals;
  final double spent;

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    color: Colors.white,
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'توزيع المصروفات',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          for (final total in totals) _CategoryBar(total: total, spent: spent),
        ],
      ),
    ),
  );
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({required this.total, required this.spent});

  final CategoryTotal total;
  final double spent;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text(total.category)),
            Text(
              formatMoney(total.amount),
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ProgressBar(value: total.amount / spent, height: 9),
      ],
    ),
  );
}

/// Advice based on how much of the income went to the largest category.
class _TipCard extends StatelessWidget {
  const _TipCard({required this.largest, required this.earned});

  static const _highShare = 0.3;

  final CategoryTotal largest;
  final double earned;

  @override
  Widget build(BuildContext context) {
    final share = largest.amount / earned;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.tipBackground,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_outline, color: AppColors.tipIcon),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              share > _highShare
                  ? 'أنفقت ${formatPercent(share)} من دخلك على ${largest.category}. خفّض هذا البند قليلًا لتزيد ادخارك.'
                  : 'مصاريفك موزعة بشكل جيد. حافظ على هدف الادخار الشهري.',
            ),
          ),
        ],
      ),
    );
  }
}
