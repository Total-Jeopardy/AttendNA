import 'package:flutter/material.dart';

import 'app_colors.dart';

@immutable
class AppColorScheme extends ThemeExtension<AppColorScheme> {
  const AppColorScheme({
    required this.brandPrimary,
    required this.brandSecondary,
    required this.brandTertiary,
    required this.headerBackground,
    required this.headerContent,
    required this.surfaceBackground,
    required this.surfaceCard,
    required this.surfaceInput,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.textOnPrimary,
    required this.borderSubtle,
    required this.accentIndicator,
    required this.semanticError,
    required this.semanticWarning,
    required this.semanticSuccess,
    required this.presentTile,
    required this.affinityFrequent,
    required this.affinityOccasional,
    required this.syncSynced,
    required this.syncPending,
    required this.syncOffline,
  });

  final Color brandPrimary;
  final Color brandSecondary;
  final Color brandTertiary;
  final Color headerBackground;
  final Color headerContent;
  final Color surfaceBackground;
  final Color surfaceCard;
  final Color surfaceInput;
  final Color textPrimary;
  final Color textSecondary;
  final Color textDisabled;
  final Color textOnPrimary;
  final Color borderSubtle;
  final Color accentIndicator;
  final Color semanticError;
  final Color semanticWarning;
  final Color semanticSuccess;
  final Color presentTile;
  final Color affinityFrequent;
  final Color affinityOccasional;
  final Color syncSynced;
  final Color syncPending;
  final Color syncOffline;

  /// Light theme mapping.
  static const light = AppColorScheme(
    brandPrimary: AppColors.brandPrimary,
    brandSecondary: AppColors.brandSecondary,
    brandTertiary: AppColors.brandTertiary,
    headerBackground: AppColors.brandPrimary,
    headerContent: AppColors.textOnPrimary,
    surfaceBackground: AppColors.surfaceBackgroundLight,
    surfaceCard: AppColors.surfaceCardLight,
    surfaceInput: AppColors.surfaceInputLight,
    textPrimary: AppColors.textPrimaryLight,
    textSecondary: AppColors.textSecondaryLight,
    textDisabled: AppColors.textDisabledLight,
    textOnPrimary: AppColors.textOnPrimary,
    borderSubtle: AppColors.borderSubtleLight,
    accentIndicator: AppColors.brandSecondary,
    semanticError: AppColors.semanticErrorLight,
    semanticWarning: AppColors.semanticWarningLight,
    semanticSuccess: AppColors.semanticSuccessLight,
    presentTile: AppColors.presentTileLight,
    affinityFrequent: AppColors.affinityFrequentLight,
    affinityOccasional: AppColors.affinityOccasionalLight,
    syncSynced: AppColors.syncSyncedLight,
    syncPending: AppColors.syncPendingLight,
    syncOffline: AppColors.syncOfflineLight,
  );

  /// Dark theme mapping.
  static const dark = AppColorScheme(
    brandPrimary: AppColors.brandPrimary,
    brandSecondary: AppColors.brandSecondary,
    brandTertiary: AppColors.brandTertiary,
    headerBackground: AppColors.brandPrimary,
    headerContent: AppColors.textOnPrimary,
    surfaceBackground: AppColors.surfaceBackgroundDark,
    surfaceCard: AppColors.surfaceCardDark,
    surfaceInput: AppColors.surfaceInputDark,
    textPrimary: AppColors.textPrimaryDark,
    textSecondary: AppColors.textSecondaryDark,
    textDisabled: AppColors.textDisabledDark,
    textOnPrimary: AppColors.textOnPrimary,
    borderSubtle: AppColors.borderSubtleDark,
    accentIndicator: AppColors.brandSecondary,
    semanticError: AppColors.semanticErrorDark,
    semanticWarning: AppColors.semanticWarningDark,
    semanticSuccess: AppColors.semanticSuccessDark,
    presentTile: AppColors.presentTileDark,
    affinityFrequent: AppColors.affinityFrequentDark,
    affinityOccasional: AppColors.affinityOccasionalDark,
    syncSynced: AppColors.syncSyncedDark,
    syncPending: AppColors.syncPendingDark,
    syncOffline: AppColors.syncOfflineDark,
  );

  @override
  AppColorScheme copyWith({
    Color? brandPrimary,
    Color? brandSecondary,
    Color? brandTertiary,
    Color? headerBackground,
    Color? headerContent,
    Color? surfaceBackground,
    Color? surfaceCard,
    Color? surfaceInput,
    Color? textPrimary,
    Color? textSecondary,
    Color? textDisabled,
    Color? textOnPrimary,
    Color? borderSubtle,
    Color? accentIndicator,
    Color? semanticError,
    Color? semanticWarning,
    Color? semanticSuccess,
    Color? presentTile,
    Color? affinityFrequent,
    Color? affinityOccasional,
    Color? syncSynced,
    Color? syncPending,
    Color? syncOffline,
  }) {
    return AppColorScheme(
      brandPrimary: brandPrimary ?? this.brandPrimary,
      brandSecondary: brandSecondary ?? this.brandSecondary,
      brandTertiary: brandTertiary ?? this.brandTertiary,
      headerBackground: headerBackground ?? this.headerBackground,
      headerContent: headerContent ?? this.headerContent,
      surfaceBackground: surfaceBackground ?? this.surfaceBackground,
      surfaceCard: surfaceCard ?? this.surfaceCard,
      surfaceInput: surfaceInput ?? this.surfaceInput,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textDisabled: textDisabled ?? this.textDisabled,
      textOnPrimary: textOnPrimary ?? this.textOnPrimary,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      accentIndicator: accentIndicator ?? this.accentIndicator,
      semanticError: semanticError ?? this.semanticError,
      semanticWarning: semanticWarning ?? this.semanticWarning,
      semanticSuccess: semanticSuccess ?? this.semanticSuccess,
      presentTile: presentTile ?? this.presentTile,
      affinityFrequent: affinityFrequent ?? this.affinityFrequent,
      affinityOccasional: affinityOccasional ?? this.affinityOccasional,
      syncSynced: syncSynced ?? this.syncSynced,
      syncPending: syncPending ?? this.syncPending,
      syncOffline: syncOffline ?? this.syncOffline,
    );
  }

  @override
  AppColorScheme lerp(AppColorScheme? other, double t) {
    if (other == null) return this;
    return AppColorScheme(
      brandPrimary: Color.lerp(brandPrimary, other.brandPrimary, t)!,
      brandSecondary: Color.lerp(brandSecondary, other.brandSecondary, t)!,
      brandTertiary: Color.lerp(brandTertiary, other.brandTertiary, t)!,
      headerBackground: Color.lerp(
        headerBackground,
        other.headerBackground,
        t,
      )!,
      headerContent: Color.lerp(headerContent, other.headerContent, t)!,
      surfaceBackground: Color.lerp(
        surfaceBackground,
        other.surfaceBackground,
        t,
      )!,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      surfaceInput: Color.lerp(surfaceInput, other.surfaceInput, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      textOnPrimary: Color.lerp(textOnPrimary, other.textOnPrimary, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      accentIndicator: Color.lerp(accentIndicator, other.accentIndicator, t)!,
      semanticError: Color.lerp(semanticError, other.semanticError, t)!,
      semanticWarning: Color.lerp(semanticWarning, other.semanticWarning, t)!,
      semanticSuccess: Color.lerp(semanticSuccess, other.semanticSuccess, t)!,
      presentTile: Color.lerp(presentTile, other.presentTile, t)!,
      affinityFrequent: Color.lerp(
        affinityFrequent,
        other.affinityFrequent,
        t,
      )!,
      affinityOccasional: Color.lerp(
        affinityOccasional,
        other.affinityOccasional,
        t,
      )!,
      syncSynced: Color.lerp(syncSynced, other.syncSynced, t)!,
      syncPending: Color.lerp(syncPending, other.syncPending, t)!,
      syncOffline: Color.lerp(syncOffline, other.syncOffline, t)!,
    );
  }
}
