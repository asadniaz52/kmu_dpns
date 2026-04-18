import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // KMU Brand Colors
  static const Color kmuGreen = Color(0xFF006B3C);        // KMU primary green
  static const Color kmuGreenLight = Color(0xFF00A85A);
  static const Color kmuGreenDark = Color(0xFF004D2A);
  static const Color kmuGold = Color(0xFFC9A84C);          // KMU accent gold
  static const Color kmuGoldLight = Color(0xFFE3C97A);

  // Background
  static const Color bgDark = Color(0xFF0D1117);
  static const Color bgSurface = Color(0xFF161B22);
  static const Color bgCard = Color(0xFF1C232E);
  static const Color bgCardLight = Color(0xFF232A38);

  // Text
  static const Color textPrimary = Color(0xFFF0F6FC);
  static const Color textSecondary = Color(0xFF8B949E);
  static const Color textMuted = Color(0xFF484F58);

  // Subjects
  static const Color anatomy = Color(0xFFEF5350);       // Red
  static const Color physiology = Color(0xFF42A5F5);    // Blue
  static const Color microbiology = Color(0xFF66BB6A);  // Green

  // Status
  static const Color success = Color(0xFF3FB950);
  static const Color warning = Color(0xFFD29922);
  static const Color error = Color(0xFFF85149);
  static const Color info = Color(0xFF58A6FF);

  // Canvas
  static const Color canvasBg = Color(0xFFFAFAFA);
  static const Color gridLine = Color(0xFFE0E0E0);

  // Gradients
  static const LinearGradient kmuGradient = LinearGradient(
    colors: [kmuGreen, kmuGreenLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroBg = LinearGradient(
    colors: [Color(0xFF0D1117), Color(0xFF161B22), Color(0xFF0D1117)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static Color subjectColor(String subject) {
    switch (subject.toLowerCase()) {
      case 'anatomy': return anatomy;
      case 'physiology': return physiology;
      case 'microbiology': return microbiology;
      default: return kmuGreen;
    }
  }
}
