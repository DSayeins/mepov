import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/launch/domain/models/launch_result.dart';

abstract class LaunchRepository {
  Future<Either<Failure, LaunchResult>> initialize();
}
