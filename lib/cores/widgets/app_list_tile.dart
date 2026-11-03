import 'package:flutter/material.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';

/// Élément d'une liste de cartes (articles, utilisateurs, promotions, transferts) : survol uniforme ;
/// avec [onTap], curseur main, focus clavier (Tab, Entrée ou Espace) et contour accent au focus.
class AppListTile extends StatefulWidget {
  const AppListTile({super.key, required Widget this.child, this.onTap, this.bordered = false, this.padding})
    : builder = null;

  /// Contenu qui dépend de la mise en évidence (survol, ou focus sur la ligne ou l'un de ses boutons) :
  /// ex. des actions visibles seulement au survol, qui restent atteignables au clavier.
  const AppListTile.builder({
    super.key,
    required Widget Function(BuildContext context, bool highlighted) this.builder,
    this.onTap,
    this.bordered = false,
    this.padding,
  }) : child = null;

  final Widget? child;
  final Widget Function(BuildContext context, bool highlighted)? builder;

  /// Action de la ligne entière ; sans elle, la ligne n'est ni cliquable ni focusable (ses boutons le
  /// restent).
  final VoidCallback? onTap;

  /// Carte autonome (fond, coins arrondis, bordure renforcée au survol) ; sinon ligne d'une liste dont
  /// le fond s'éclaircit au survol.
  final bool bordered;

  /// Marge intérieure ; par défaut 16 pour une carte, 20 × 12 pour une ligne.
  final EdgeInsetsGeometry? padding;

  @override
  State<AppListTile> createState() => _AppListTileState();
}

class _AppListTileState extends State<AppListTile> {
  bool _hovered = false;
  bool _focused = false;

  // Focus sur un bouton de la ligne (Tab) : la ligne est mise en évidence comme au survol.
  bool _focusWithin = false;

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final onTap = w.onTap;
    final padding =
        w.padding ??
        (w.bordered
            ? const EdgeInsets.all(AppSpacing.lg)
            : const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md));

    final highlighted = _hovered || _focused || _focusWithin;

    final Color borderColor;
    if (_focused) {
      borderColor = AppColors.accent;
    } else if (w.bordered) {
      borderColor = highlighted ? AppColors.borderStrong : AppColors.border;
    } else {
      borderColor = Colors.transparent;
    }

    final tile = AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      padding: padding,
      decoration: BoxDecoration(
        color: !w.bordered && highlighted ? AppColors.bgElevated : AppColors.bgSurface,
        borderRadius: w.bordered ? BorderRadius.circular(AppRadius.lg) : null,
        // Bordure transparente hors focus pour une ligne : la taille ne change pas au focus.
        border: Border.all(color: borderColor),
      ),
      // Écoute seulement le focus des descendants (boutons) : ne prend pas le focus lui-même.
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (v) => setState(() => _focusWithin = v),
        child: w.child ?? w.builder!(context, highlighted),
      ),
    );

    // Survol pour toutes les lignes (le détecteur ne le signale que s'il est actif).
    final row = MouseRegion(
      cursor: onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: FocusableActionDetector(
        enabled: onTap != null,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {if (onTap != null) ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => onTap())},
        child: GestureDetector(onTap: onTap, child: tile),
      ),
    );

    // Lecteur d'écran : un élément de liste, annoncé comme bouton s'il est cliquable.
    return Semantics(container: true, button: onTap != null, child: row);
  }
}
