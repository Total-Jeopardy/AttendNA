/// Corner radius tokens — InvigilApp component scale.
///
/// Values are logical pixels (dp) per PRD.
abstract final class AppRadii {
  AppRadii._();

  /// PRD `radius.sm` — 4dp. Tags, small chips.
  static const double sm = 4;

  /// PRD `radius.md` — 8dp. Buttons, inputs.
  static const double md = 10;

  /// PRD `radius.lg` — 12dp. Cards and prominent surfaces.
  static const double lg = 16;

  /// PRD `radius.xl` — 20dp. Bottom sheets.
  static const double xl = 20;

  /// PRD `radius.pill` — 999dp. Segmented controls, badges, and chips.
  static const double pill = 999;
}
