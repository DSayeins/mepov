import 'package:equatable/equatable.dart';
import 'package:mepov/cores/helpers/app_texts.dart';

/// Problème rendu par le serveur lors d'une synchronisation ou d'un appel à l'API.
/// Un problème réseau (pas de réponse) n'en est pas un : la synchronisation réessaie seule.
sealed class SyncIssue extends Equatable {
  const SyncIssue();

  /// Message affiché à l'utilisateur.
  String get message;

  @override
  List<Object?> get props => [];
}

/// Raison pour laquelle le serveur n'a pas été atteint (pas de réponse). Ce n'est pas un [SyncIssue] :
/// la synchronisation automatique réessaie sans rien signaler ; une synchronisation manuelle l'affiche.
enum SyncUnreachable {
  /// Aucun serveur actif : adresse vide, rien n'est envoyé.
  noServer,

  /// Handshake TLS ou certificat refusé par le poste.
  insecureConnection,

  /// Réseau indisponible, délai dépassé, serveur éteint.
  network;

  String get message => switch (this) {
    SyncUnreachable.noServer => AppTexts.syncUnreachableNoServer,
    SyncUnreachable.insecureConnection => AppTexts.syncUnreachableInsecure,
    SyncUnreachable.network => AppTexts.syncUnreachableNetwork,
  };
}

/// 401 : token expiré, révoqué ou régénéré. Il faut se reconnecter au serveur.
final class SyncUnauthorized extends SyncIssue {
  const SyncUnauthorized();

  @override
  String get message => AppTexts.syncIssueUnauthorized;
}

/// 403 : le compte n'est rattaché à aucune boutique. À régler par un administrateur.
final class SyncNoShop extends SyncIssue {
  const SyncNoShop();

  @override
  String get message => AppTexts.syncIssueNoShop;
}

/// 422 : données refusées. [fields] contient les champs en cause (ex. `expenses.0.amount`).
final class SyncInvalidData extends SyncIssue {
  const SyncInvalidData(this.fields);

  final List<String> fields;

  @override
  String get message => AppTexts.syncIssueInvalidData;

  @override
  List<Object?> get props => [fields];
}

/// Transfert mis en file hors ligne, puis refusé par le serveur à l'envoi (ex. destination
/// introuvable) : retiré de la file, le stock n'a pas été décompté.
final class SyncTransferRejected extends SyncIssue {
  const SyncTransferRejected({required this.productName, required this.toShop, this.reason});

  final String productName;
  final String toShop;

  /// Message du serveur.
  final String? reason;

  @override
  String get message => AppTexts.syncIssueTransferRejected(productName, toShop, reason);

  @override
  List<Object?> get props => [productName, toShop, reason];
}

/// 500 : erreur du serveur ; [reference] permet au backend de la retrouver. Nouvel essai automatique.
final class SyncServerError extends SyncIssue {
  const SyncServerError(this.reference);

  final String? reference;

  @override
  String get message => AppTexts.syncIssueServerError;

  @override
  List<Object?> get props => [reference];
}
