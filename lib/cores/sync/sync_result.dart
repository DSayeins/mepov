import 'package:equatable/equatable.dart';
import 'package:mepov/cores/sync/sync_issue.dart';

class SyncResult extends Equatable {
  const SyncResult({
    required this.synced,
    required this.failed,
    required this.pending,
    this.issue,
    this.unreachable,
  });

  /// Nombre d'entrées synchronisées avec succès.
  final int synced;

  /// Nombre d'entrées en erreur API (conflit, validation…).
  final int failed;

  /// Nombre d'entrées encore en attente (réseau indisponible ou erreurs).
  final int pending;

  /// Problème rendu par le serveur, s'il y en a un.
  final SyncIssue? issue;

  /// Raison pour laquelle le serveur n'a pas été atteint, s'il ne l'a pas été.
  final SyncUnreachable? unreachable;

  bool get allSynced => pending == 0 && failed == 0;

  @override
  List<Object?> get props => [synced, failed, pending, issue, unreachable];

  @override
  String toString() =>
      'SyncResult(synced: $synced, failed: $failed, pending: $pending, issue: $issue, unreachable: $unreachable)';
}
