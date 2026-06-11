import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/client.dart';

abstract class CreditRepository {
  /// Retourne la liste des clients ayant des crédits en cours pour la boutique.
  Future<Either<Failure, List<Client>>> getCredits();

  /// Exporte les crédits d'un client vers un fichier Excel. Retourne le chemin du fichier généré.
  Future<Either<Failure, String>> exportCredits(Client client);
}
