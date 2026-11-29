import 'package:flutter/material.dart';

/// Central colour palette for the Smart Cook application.
class AppColors {
  // Prevent creating instances of this class.
  AppColors._();

  // Brand colours
  static const Color primary = Color(0xFF2E7D32);
  static const Color secondary = Color(0xFF81C784);

  // Background and surface colours
  static const Color background = Color(0xFFFFF8EE);
  static const Color surface = Color(0xFFFFFFFF);

  // Text colours
  static const Color textPrimary = Color(0xFF26332A);
  static const Color textSecondary = Color(0xFF647067);

  // Status colours
  static const Color success = Color(0xFF2E7D32);
  static const Color error = Color(0xFFC62828);
  static const Color warning = Color(0xFFF9A825);
  static const Color info = Color(0xFF1565C0);

  // Supporting UI colours
  static const Color border = Color(0xFFDCE5DC);
  static const Color disabled = Color(0xFFBDBDBD);
  static const Color divider = Color(0xFFE5EAE5);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color favourite = Color(0xFFE53935);
}
