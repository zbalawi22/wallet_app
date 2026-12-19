import 'package:flutter/material.dart';

abstract final class AppColors {
  static const green = Color(0xFF1E7048);
  static const softGreen = Color(0xFFE8F4EB);
  static const red = Color(0xFFB34842);
  static const background = Color(0xFFF7FAF7);
  static const track = Color(0xFFE2E9E3);
  static const softGreenTrack = Color(0xFFC9E0D0);
  static const tipBackground = Color(0xFFFFF1DC);
  static const tipIcon = Color(0xFF956200);
}

final appTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.green,
    primary: AppColors.green,
  ),
  scaffoldBackgroundColor: AppColors.background,
);

/// The large green button used as a screen's main action.
final primaryButtonStyle = FilledButton.styleFrom(
  backgroundColor: AppColors.green,
  padding: const EdgeInsets.all(16),
);
