import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/entry.dart';
import '../state/wallet_scope.dart';
import '../widgets/empty_state.dart';
import '../widgets/entry_tile.dart';
import '../widgets/screen_header.dart';

class EntriesScreen extends StatelessWidget {
  const EntriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final entries = WalletScope.of(context).monthlyEntries;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(18, 20, 18, 0),
          child: ScreenHeader(
            title: 'العمليات',
            subtitle: 'كل حركاتك خلال الشهر',
          ),
        ),
        Expanded(
          child: entries.isEmpty
              ? const EmptyState(
                  icon: Icons.receipt_long,
                  text: 'لا توجد عمليات في هذا الشهر.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 100),
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) =>
                      _buildDismissible(context, entries[index]),
                ),
        ),
      ],
    );
  }

  Widget _buildDismissible(BuildContext context, Entry entry) => Dismissible(
    key: ValueKey(entry.id),
    direction: DismissDirection.endToStart,
    background: Container(
      color: AppColors.red,
      alignment: AlignmentDirectional.centerEnd,
      padding: const EdgeInsetsDirectional.only(end: 20),
      child: const Icon(Icons.delete_outline, color: Colors.white),
    ),
    onDismissed: (_) => WalletScope.read(context).removeEntry(entry.id),
    child: EntryTile(entry: entry),
  );
}
