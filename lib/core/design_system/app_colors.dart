import 'package:flutter/material.dart';

abstract final class AppColors {
  AppColors._();

  // Brand

  /// Navy. App bars, primary buttons, headings.
  static const Color brandPrimary = Color(0xFF0F2744);

  /// Teal. Present states, CTAs, active indicators.
  static const Color brandSecondary = Color(0xFF00BFA5);

  /// Slate. Neutral icons, dividers, supporting UI.
  static const Color brandTertiary = Color(0xFF5B6B7C);

  // Surfaces

  static const Color surfaceBackgroundLight = Color(0xFFF5F7FA);
  static const Color surfaceBackgroundDark = Color(0xFF111827);
  static const Color surfaceCardLight = Color(0xFFFFFFFF);
  static const Color surfaceCardDark = Color(0xFF1F2937);
  static const Color surfaceInputLight = Color(0xFFFFFFFF);
  static const Color surfaceInputDark = Color(0xFF374151);

  // Text

  static const Color textPrimaryLight = Color(0xFF111827);
  static const Color textPrimaryDark = Color(0xFFF9FAFB);
  static const Color textSecondaryLight = Color(0xFF6B7280);
  static const Color textSecondaryDark = Color(0xFF9CA3AF);
  static const Color textDisabledLight = Color(0xFFD1D5DB);
  static const Color textDisabledDark = Color(0xFF4B5563);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Borders

  static const Color borderSubtleLight = Color(0xFFD1D5DB);
  static const Color borderSubtleDark = Color(0xFF374151);

  // Semantic

  static const Color semanticErrorLight = Color(0xFFC62828);
  static const Color semanticErrorDark = Color(0xFFEF5350);
  static const Color semanticWarningLight = Color(0xFFF9A825);
  static const Color semanticWarningDark = Color(0xFFFFD54F);
  static const Color semanticSuccessLight = Color(0xFF2E7D32);
  static const Color semanticSuccessDark = Color(0xFF4CAF50);

  // Attendance and intelligence

  static const Color presentTileLight = Color(0xFFE0F7F4);
  /// Slightly lifted from [surfaceCardDark] so selected rows read in dark mode.
  static const Color presentTileDark = Color(0xFF134E4A);
  static const Color affinityFrequentLight = Color(0xFFE6F4EA);
  static const Color affinityFrequentDark = Color(0xFF166534);
  static const Color affinityOccasionalLight = Color(0xFFFFF8E1);
  static const Color affinityOccasionalDark = Color(0xFF713F12);

  // Sync status dots

  static const Color syncSyncedLight = Color(0xFF2E7D32);
  static const Color syncSyncedDark = Color(0xFF4CAF50);
  static const Color syncPendingLight = Color(0xFFF9A825);
  static const Color syncPendingDark = Color(0xFFFFD54F);
  static const Color syncOfflineLight = Color(0xFFC62828);
  static const Color syncOfflineDark = Color(0xFFEF5350);
}
