import 'package:flutter/material.dart';
import 'package:invigil_app/core/design_system/app_colors.dart';
import 'package:invigil_app/core/design_system/app_spacing.dart';
import 'package:invigil_app/core/design_system/app_radii.dart';
import 'package:invigil_app/core/design_system/app_typography.dart';

/// Faculty label chip with distinct colors for FoCIS, FoE / hybrid, Business Campus.
class FacultyChip extends StatelessWidget {
  const FacultyChip({super.key, required this.faculty});

  final String faculty;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (bg, fg) = _colorsForFaculty(faculty, isDark);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space2,
          vertical: AppSpacing.space1,
        ),
        child: Text(
          faculty,
          style: AppTypography.caption.copyWith(
            color: fg,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

(Color bg, Color fg) _colorsForFaculty(String faculty, bool isDark) {
  final t = faculty.trim();
  if (t == 'Business Campus' || t.contains('Business Campus')) {
    return (
      isDark ? const Color(0xFF92400E) : const Color(0xFFFEF3C7),
      isDark ? const Color(0xFFFFF7ED) : const Color(0xFF92400E),
    );
  }
  if (t.contains('FoE')) {
    return (
      isDark ? const Color(0xFF1D4ED8) : const Color(0xFFDBEAFE),
      isDark ? const Color(0xFFEFF6FF) : AppColors.brandPrimary,
    );
  }
  if (t.contains('FoCIS')) {
    return (
      isDark ? const Color(0xFF047857) : const Color(0xFFD1FAE5),
      isDark ? const Color(0xFFECFDF5) : const Color(0xFF047857),
    );
  }
  return (
    isDark ? AppColors.surfaceInputDark : AppColors.brandTertiary,
    isDark ? AppColors.textPrimaryDark : AppColors.textOnPrimary,
  );
}
