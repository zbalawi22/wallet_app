import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/goal.dart';
import '../state/wallet_scope.dart';
import '../widgets/empty_state.dart';
import '../widgets/fund_goal_dialog.dart';
import '../widgets/new_goal_sheet.dart';
import '../widgets/progress_bar.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final goals = WalletScope.of(context).goals;
    return Scaffold(
      appBar: AppBar(title: const Text('أهداف الادخار')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          if (goals.isEmpty)
            const EmptyState(
              icon: Icons.flag_outlined,
              text: 'أنشئ هدفك الأول لتتابع الادخار.',
            )
          else
            for (final goal in goals) _GoalCard(goal: goal),
          OutlinedButton.icon(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => const NewGoalSheet(),
            ),
            icon: const Icon(Icons.add),
            label: const Text('إنشاء هدف جديد'),
          ),
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal});

  final Goal goal;

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    color: Colors.white,
    margin: const EdgeInsets.only(bottom: 12),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: AppColors.softGreen,
                foregroundColor: AppColors.green,
                child: Icon(Icons.flag),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${formatMoney(goal.saved)} من ${formatMoney(goal.target)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              Text(formatPercent(goal.progress)),
            ],
          ),
          const SizedBox(height: 12),
          ProgressBar(value: goal.progress, height: 4),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => FundGoalDialog(goal: goal),
              ),
              icon: const Icon(Icons.add, size: 17),
              label: const Text('إضافة ادخار'),
            ),
          ),
        ],
      ),
    ),
  );
}
