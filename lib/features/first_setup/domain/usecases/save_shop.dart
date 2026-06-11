import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/features/first_setup/domain/repository/first_setup_repository.dart';

class SaveShop {
  const SaveShop(this._repository);
  final FirstSetupRepository _repository;
  Future<Either<Failure, void>> call(Shop shop) => _repository.saveShop(shop);
}
