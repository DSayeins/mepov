import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/sync/sync_result.dart';

abstract class SyncRepository {
  Future<Either<Failure, SyncResult>> sync();
}
