import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:mepov/cores/services/shop_service.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/features/cashier/data/datasource/closure_local_datasource.dart';
import 'package:mepov/features/cashier/data/service/ticket_z_service.dart';
import 'package:mepov/features/cashier/domain/models/current_register.dart';
import 'package:mepov/features/cashier/domain/repository/closure_repository.dart';

class ClosureRepositoryImpl implements ClosureRepository {
  ClosureRepositoryImpl({
    required ClosureLocalDatasource localDatasource,
    required ShopService shopService,
    required UserService userService,
    required TicketZService ticketZService,
    DateTime Function() clock = DateTime.now,
  }) : _local = localDatasource,
       _shop = shopService,
       _user = userService,
       _ticketZ = ticketZService,
       _clock = clock;

  final ClosureLocalDatasource _local;
  final TicketZService _ticketZ;
  final ShopService _shop;
  final UserService _user;
  final DateTime Function() _clock;

  String get _shopId => _shop.shopId ?? '';

  @override
  Future<Either<Failure, CurrentRegister>> getCurrentRegister() async {
    try {
      final start = await _local.currentStart(_shopId);
      final entry = await _local.summarize(start, _clock());
      return Right(CurrentRegister(start: start, entry: entry));
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, CashierClosure>> close({required int counted, ClosureReason? reason, String? comment}) async {
    try {
      return Right(
        await _local.close(
          shopId: _shopId,
          shopName: _shop.shopName ?? AppTexts.appName,
          counted: counted,
          reason: reason,
          comment: comment,
          userId: _user.id?.toString() ?? '',
          userName: _user.name ?? '',
          now: _clock(),
        ),
      );
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, bool>> hasPending() async {
    try {
      return Right(await _local.hasPending(_shopId, _clock()));
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, List<CashierClosure>>> getClosures({DateTime? from, DateTime? to}) async {
    try {
      return Right(await _local.getClosures(_shopId, from: from, to: to));
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> printTicketZ(CashierClosure closure) async {
    try {
      await _ticketZ.print(closure);
      return const Right(unit);
    } catch (_) {
      return const Left(UnknownFailure(message: AppTexts.ticketZError));
    }
  }
}
