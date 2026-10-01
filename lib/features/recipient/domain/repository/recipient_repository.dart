import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/recipient/domain/models/recipient.dart';

abstract class RecipientRepository {
  Future<Either<Failure, List<Recipient>>> getAll();
  Future<Either<Failure, Unit>> create(String name);
  Future<Either<Failure, Unit>> delete(int id);
}
