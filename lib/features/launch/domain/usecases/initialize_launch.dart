import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/launch/domain/models/launch_result.dart';
import 'package:mepov/features/launch/domain/repository/launch_repository.dart';

class InitializeLaunch {
  const InitializeLaunch(this._repository);

  final LaunchRepository _repository;

  Future<Either<Failure, LaunchResult>> call() => _repository.initialize();
}
