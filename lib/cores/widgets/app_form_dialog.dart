import 'dart:async';

import 'package:flutter/material.dart';

/// Ouvre une fenêtre de saisie : un clic à côté ne la ferme pas (la saisie serait perdue), Échap et le
/// bouton Annuler la ferment.
///
/// Avec `barrierDismissible: false`, Flutter désactive aussi Échap ; il est rétabli ici en traitant
/// l'intention de fermeture dans la fenêtre, où le focus est gardé ([_DialogFocus]).
Future<T?> showFormDialog<T>({required BuildContext context, required WidgetBuilder builder}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => Actions(
      actions: {
        DismissIntent: CallbackAction<DismissIntent>(
          onInvoke: (_) {
            Navigator.of(dialogContext).maybePop();
            return null;
          },
        ),
      },
      child: _DialogFocus(child: builder(dialogContext)),
    ),
  );
}

/// Garde le focus dans la fenêtre, sans quoi Échap n'y arrive pas : à l'ouverture si aucun champ ne le
/// demande (`autofocus`), puis chaque fois que plus rien ne l'a (clic hors d'un champ).
class _DialogFocus extends StatefulWidget {
  const _DialogFocus({required this.child});

  final Widget child;

  @override
  State<_DialogFocus> createState() => _DialogFocusState();
}

class _DialogFocusState extends State<_DialogFocus> {
  final _node = FocusNode(skipTraversal: true);

  @override
  void initState() {
    super.initState();
    // Un champ `autofocus` fait sa demande juste après la construction : celle-ci passe derrière (microtâche),
    // et n'a d'effet que si aucun champ n'a pris le focus.
    WidgetsBinding.instance.addPostFrameCallback((_) => scheduleMicrotask(_startKeepingFocus));
  }

  void _startKeepingFocus() {
    if (!mounted) return;
    _node.enclosingScope?.autofocus(_node);
    FocusManager.instance.addListener(_keepFocus);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_keepFocus);
    _node.dispose();
    super.dispose();
  }

  void _keepFocus() {
    final dialog = _node.enclosingScope;
    if (dialog != null && FocusManager.instance.primaryFocus == dialog) _node.requestFocus();
  }

  @override
  Widget build(BuildContext context) => Focus(focusNode: _node, child: widget.child);
}
