import 'package:flutter/material.dart';

/// GestuLens color palette — dark, premium computer-vision aesthetic.
abstract final class AppColors {
  static const Color primaryBackground = Color(0xFF0B1120);
  static const Color secondaryBackground = Color(0xFF111827);
  static const Color cardBackground = Color(0xFF1E293B);
  static const Color primaryAccent = Color(0xFF14B8A6);
  static const Color secondaryAccent = Color(0xFF38BDF8);
  static const Color mainText = Color(0xFFF8FAFC);
  static const Color secondaryText = Color(0xFF94A3B8);
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color border = Color(0xFF334155);
  static const Color overlay = Color(0x990B1120);

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryAccent, secondaryAccent],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1E293B), Color(0xFF162032)],
  );
}
