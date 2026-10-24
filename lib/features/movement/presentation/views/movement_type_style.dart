part of 'movement_screen.dart';

// ─────────────────────────────────────────────
//  TYPE STYLE
// ─────────────────────────────────────────────

/// Couleurs et icône de chaque type, partagées par le formulaire, la liste et l'en-tête.
/// Côté présentation : le modèle `MovementType` reste indépendant de Flutter.
extension _MovementTypeStyle on MovementType {
  Color get color => switch (this) {
    MovementType.stockIn => AppColors.success,
    MovementType.stockOut => AppColors.danger,
    MovementType.adjustment => AppColors.warning,
  };

  Color get softColor => switch (this) {
    MovementType.stockIn => AppColors.successSoft,
    MovementType.stockOut => AppColors.dangerSoft,
    MovementType.adjustment => AppColors.warningSoft,
  };

  IconData get icon => switch (this) {
    MovementType.stockIn => Icons.south_rounded,
    MovementType.stockOut => Icons.north_rounded,
    MovementType.adjustment => Icons.tune_rounded,
  };
}
