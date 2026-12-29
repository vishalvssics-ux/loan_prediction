import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Emerald Dark Green + Lime Accent Fintech Palette (matching reference UI)
  static const Color primary = Color(0xFF063B2C); // Deep Forest Green
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF0D5C45); // Rich Emerald Green
  static const Color limeAccent = Color(0xFFA6F053); // Vibrant Lime Green CTA
  static const Color onLimeAccent = Color(0xFF0A261D); // Dark Ink on Lime
  static const Color secondary = Color(0xFFECF5F0); // Soft Mint Icon Tile
  static const Color onSecondary = Color(0xFF144234);
  static const Color navBarDark = Color(0xFF0A3A2D); // Floating Bottom Bar
  static const Color success = Color(0xFF15803D);
  static const Color successContainer = Color(0xFFD1FAE5);
  static const Color onSuccessContainer = Color(0xFF064E3B);
  static const Color warning = Color(0xFFB45309);
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFBA1A1A);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);
  static const Color surface = Color(0xFFF4F7F5); // Crisp Light Surface
  static const Color surfaceLow = Color(0xFFE9F0EC);
  static const Color surfaceLowest = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF11211B);
  static const Color onSurfaceVariant = Color(0xFF566B62);
  static const Color outlineVariant = Color(0xFFD4E2DA);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF042D21), Color(0xFF0A4F3B), Color(0xFF063B2C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient verticalGradient = LinearGradient(
    colors: [Color(0xFF042D21), Color(0xFF0D5C45)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
