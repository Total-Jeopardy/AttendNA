import 'package:flutter/material.dart';

/// Typography tokens — InvigilApp PRD v1.0 §10.2.
///
/// Uses platform default font (no extra font packages).
abstract final class AppTypography {
  AppTypography._();

  static const FontWeight _bold = FontWeight.w700;

  /// PRD `type.h1` — 32sp bold. Screen titles (not used in header).
  static const TextStyle h1 = TextStyle(fontSize: 32, fontWeight: _bold);

  /// PRD `type.h2` — 28sp bold. Major section titles.
  static const TextStyle h2 = TextStyle(fontSize: 28, fontWeight: _bold);

  /// PRD `type.h3` — 24sp bold. Detail screen title in AppDetailHeader.
  static const TextStyle h3 = TextStyle(fontSize: 24, fontWeight: _bold);

  /// PRD `type.bodyLg` — 18sp regular. Prominent list row title.
  static const TextStyle bodyLg = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w400,
  );

  /// PRD `type.bodyMd` — 16sp regular. Standard body text.
  static const TextStyle bodyMd = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
  );

  /// Alias matching common UI naming; same as [bodyMd] (PRD uses `bodyMd`).
  static const TextStyle body = bodyMd;

  /// PRD `type.bodySm` — 14sp regular. Secondary / subdued text.
  static const TextStyle bodySm = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
  );

  /// PRD `type.caption` — 12sp regular. Bottom nav labels.
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
  );
}
