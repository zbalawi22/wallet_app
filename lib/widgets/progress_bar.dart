import 'package:flutter/material.dart';

import '../core/theme.dart';

class ProgressBar extends StatelessWidget {
  const ProgressBar({
    super.key,
    required this.value,
    this.height = 8,
    this.color = AppColors.green,
    this.trackColor = AppColors.track,
  });

  /// Progress from 0 to 1.
  final double value;
  final double height;
  final Color color;
  final Color trackColor;

  @override
  Widget build(BuildContext context) => LinearProgressIndicator(
    value: value,
    minHeight: height,
    color: color,
    backgroundColor: trackColor,
    borderRadius: BorderRadius.circular(8),
  );
}
