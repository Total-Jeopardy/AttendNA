import 'package:flutter/material.dart';
import 'package:invigil_app/core/design_system/app_color_scheme.dart';
import 'package:invigil_app/core/design_system/app_spacing.dart';

void showAppSnackBar(
  BuildContext context, {
  required String message,
  bool isError = false,
  IconData? icon,
}) {
  final colors = Theme.of(context).extension<AppColorScheme>()!;
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final bg = isError
      ? colors.semanticError
      : (isDark ? colors.brandPrimary : colors.brandSecondary);
  final fg = colors.textOnPrimary;
  final ic =
      icon ?? (isError ? Icons.error_outline : Icons.check_circle_outline);

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: bg,
      content: Row(
        children: [
          Icon(ic, color: fg, size: 22),
          const SizedBox(width: AppSpacing.space3),
          Expanded(
            child: Text(message, style: TextStyle(color: fg)),
          ),
        ],
      ),
    ),
  );
}
