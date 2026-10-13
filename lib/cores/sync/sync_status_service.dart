import 'package:flutter/foundation.dart';
import 'package:mepov/cores/sync/sync_issue.dart';

/// Dernier problème rendu par le serveur, partagé entre la synchronisation automatique (toutes les
/// 5 minutes), la synchronisation manuelle et les autres appels à l'API. Affiché dans la barre du haut.
class SyncStatusService {
  final ValueNotifier<SyncIssue?> issue = ValueNotifier(null);

  void report(SyncIssue value) => issue.value = value;

  /// Après une synchronisation réussie, ou un nouveau token enregistré.
  void clear() => issue.value = null;
}
