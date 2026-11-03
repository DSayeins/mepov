import 'package:flutter/material.dart';

/// Ouvre une fenêtre de saisie : un clic à côté ne la ferme pas (la saisie serait perdue), Échap et le
/// bouton Annuler la ferment.
///
/// Avec `barrierDismissible: false`, Flutter désactive aussi Échap ; il est rétabli ici en traitant
/// l'intention de fermeture dans la fenêtre (le focus y est placé à l'ouverture).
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
      child: Focus(autofocus: true, child: builder(dialogContext)),
    ),
  );
}
