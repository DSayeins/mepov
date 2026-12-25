import 'package:flutter/material.dart';

/// Zone cliquable accessible au clavier (Tab pour le focus, Entrée ou Espace pour activer) et annoncée
/// par le lecteur d'écran. [builder] reçoit l'état de focus pour le mettre en évidence. Désactivée si
/// [onTap] est null.
class AppPressable extends StatefulWidget {
  const AppPressable({
    super.key,
    required this.onTap,
    required this.builder,
    this.cursor = SystemMouseCursors.click,
    this.label,
    this.chosen,
    this.checked,
    this.expanded,
    this.autofocus = false,
  }) : assert(chosen == null || checked == null);

  final VoidCallback? onTap;
  final Widget Function(bool focused) builder;
  final MouseCursor cursor;

  /// Nom lu par le lecteur d'écran, avant le contenu ; inutile si le contenu se suffit.
  final String? label;

  /// Choix exclusif (onglet, mode de vente ou de paiement) : annoncé comme bouton radio, coché ou non.
  final bool? chosen;

  /// Filtre qui s'active et se retire : annoncé comme case, cochée ou non.
  final bool? checked;

  /// Contenu dépliable : annoncé ouvert ou fermé.
  final bool? expanded;

  /// Prend le focus à l'ouverture de l'écran ou de la fenêtre.
  final bool autofocus;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final onTap = w.onTap;
    return Semantics(
      container: true,
      button: w.chosen == null && w.checked == null,
      inMutuallyExclusiveGroup: w.chosen != null,
      checked: w.chosen ?? w.checked,
      expanded: w.expanded,
      enabled: onTap != null,
      label: w.label,
      child: FocusableActionDetector(
        enabled: onTap != null,
        autofocus: w.autofocus,
        mouseCursor: onTap != null ? w.cursor : MouseCursor.defer,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => onTap?.call())},
        child: GestureDetector(onTap: onTap, child: w.builder(_focused)),
      ),
    );
  }
}
