import 'package:flutter/material.dart';
import '../config/constants.dart';

class AppColors {
  // Brand Base Colors
  static const Color darkBackground = Color(0xFF0F1117);
  static const Color darkSurface = Color(0xFF181B24);
  static const Color darkCard = Color(0xFF222634);
  
  static const Color lightBackground = Color(0xFFF7F9FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFF0F4F9);

  // Accent Themes
  static Color getPrimaryAccent(AppAccentColor accent) {
    switch (accent) {
      case AppAccentColor.amethyst:
        return const Color(0xFF7C4DFF);
      case AppAccentColor.emerald:
        return const Color(0xFF10B981);
      case AppAccentColor.obsidian:
        return const Color(0xFF64748B);
      case AppAccentColor.sunset:
        return const Color(0xFFF97316);
      case AppAccentColor.sapphire:
        return const Color(0xFF0EA5E9);
    }
  }

  static Color getSecondaryAccent(AppAccentColor accent) {
    switch (accent) {
      case AppAccentColor.amethyst:
        return const Color(0xFFB388FF);
      case AppAccentColor.emerald:
        return const Color(0xFF34D399);
      case AppAccentColor.obsidian:
        return const Color(0xFF94A3B8);
      case AppAccentColor.sunset:
        return const Color(0xFFFDBA74);
      case AppAccentColor.sapphire:
        return const Color(0xFF38BDF8);
    }
  }

  // Functional Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Glassmorphism overlays
  static Color darkGlass = const Color(0xFF1E2230).withAlpha(180);
  static Color lightGlass = const Color(0xFFFFFFFF).withAlpha(200);
}
