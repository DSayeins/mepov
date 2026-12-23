import 'package:flutter/widgets.dart';

/// Réglages d'affichage des sections (onglet, recherche, filtres, période), conservés quand on change de
/// section : le routeur recrée l'écran à chaque fois. Portée par `AppShell`, donc oubliée à la déconnexion.
class SectionMemory extends InheritedWidget {
  const SectionMemory({super.key, required this.values, required super.child});

  /// Onglet des transferts : lu par l'écran, remis à « Envoyés » par l'alerte d'un transfert refusé.
  static const transferTab = 'transfers.tab';

  final Map<String, Object?> values;

  /// Null hors du shell. Sans abonnement : modifier une valeur ne redessine rien, l'écran s'en charge.
  static Map<String, Object?>? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SectionMemory>()?.values;

  @override
  bool updateShouldNotify(SectionMemory oldWidget) => false;
}

/// Champs d'un écran conservés par [SectionMemory] : à déclarer en accesseurs, modifiés dans `setState`.
///
/// ```dart
/// String get _query => recall('clients.query', '');
/// set _query(String value) => remember('clients.query', value);
/// ```
mixin SectionMemoryMixin<T extends StatefulWidget> on State<T> {
  // Hors du shell (tests), les valeurs vivent le temps de l'écran.
  late final Map<String, Object?> _values = SectionMemory.maybeOf(context) ?? {};

  V recall<V>(String key, V initial) => _values.containsKey(key) ? _values[key] as V : initial;

  void remember(String key, Object? value) => _values[key] = value;
}
