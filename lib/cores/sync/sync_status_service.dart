import 'package:flutter/foundation.dart';
import 'package:mepov/cores/sync/sync_issue.dart';

/// Dernier problème rendu par le serveur, partagé entre la synchronisation automatique (toutes les
/// 5 minutes), la synchronisation manuelle et les autres appels à l'API. Affiché dans la barre du haut.
class SyncStatusService {
  final ValueNotifier<SyncIssue?> issue = ValueNotifier(null);

  void report(SyncIssue value) => issue.value = value;

  /// Après une synchronisation réussie, ou un nouveau token enregistré. Un transfert refusé n'est pas
  /// un problème de synchronisation : il reste affiché jusqu'à ce que l'utilisateur le consulte.
  void clear() {
    if (issue.value is! SyncTransferRejected) issue.value = null;
  }

  /// L'utilisateur a pris connaissance du problème.
  void dismiss() => issue.value = null;
}
