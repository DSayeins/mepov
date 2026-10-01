import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/recipient/data/datasource/recipient_local_datasource.dart';
import 'package:mepov/features/recipient/domain/models/recipient.dart';
import 'package:mepov/features/recipient/domain/repository/recipient_repository.dart';

class RecipientRepositoryImpl implements RecipientRepository {
  const RecipientRepositoryImpl(this._datasource);

  final RecipientLocalDatasource _datasource;

  @override
  Future<Either<Failure, List<Recipient>>> getAll() async {
    try {
      return Right(await _datasource.getAll());
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> create(String name) async {
    try {
      await _datasource.insert(name);
      return const Right(unit);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> delete(int id) async {
    try {
      await _datasource.delete(id);
      return const Right(unit);
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }
}
