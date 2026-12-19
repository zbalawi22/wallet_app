import 'package:flutter/material.dart';

import '../widgets/empty_state.dart';

class LoadErrorScreen extends StatelessWidget {
  const LoadErrorScreen({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const EmptyState(
            icon: Icons.error_outline,
            text: 'تعذّر تحميل بيانات محفظتك.',
          ),
          FilledButton(onPressed: onRetry, child: const Text('إعادة المحاولة')),
        ],
      ),
    ),
  );
}
