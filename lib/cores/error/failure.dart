import 'package:mepov/cores/helpers/app_texts.dart';

/// Classe de base pour toutes les erreurs métier.
/// Ne pas instancier directement — utiliser une sous-classe.
abstract class Failure {
  const Failure({required this.message});

  /// Message lisible décrivant l'erreur.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Erreur retournée par le serveur ou l'API distante.
class ServerFailure extends Failure {
  const ServerFailure({super.message = AppTexts.errorConnection});
}

/// Erreur survenant lors d'une opération en base de données.
class DatabaseFailure extends Failure {
  const DatabaseFailure({super.message = AppTexts.errorDatabase});
}

/// Erreur de validation : données incomplètes ou incorrectes (422).
/// [errors] contient les messages par champ : `{'email': ['champ requis']}`.
class ValidationFailure extends Failure {
  const ValidationFailure({super.message = AppTexts.invalidFormat, this.errors});

  final Map<String, List<String>>? errors;
}

/// Ressource demandée introuvable en base de données.
class NotFoundFailure extends Failure {
  const NotFoundFailure({super.message = AppTexts.errorNotFound});
}

/// Erreur inattendue non couverte par les autres types.
class UnknownFailure extends Failure {
  const UnknownFailure({super.message = AppTexts.errorGeneric});
}
