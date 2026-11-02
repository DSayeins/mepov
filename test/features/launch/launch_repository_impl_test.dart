import 'package:dartz/dartz.dart' show Either;
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/session.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/services/shop_service.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/sync/sync_worker.dart';
import 'package:mepov/features/launch/data/datasource/launch_local_datasource.dart';
import 'package:mepov/features/launch/data/repository/launch_repository_impl.dart';
import 'package:mepov/features/launch/domain/models/launch_result.dart';
import 'package:mepov/features/transfer/data/service/transfer_worker.dart';
import 'package:mocktail/mocktail.dart';

class _MockDatasource extends Mock implements LaunchLocalDatasource {}

class _MockSyncWorker extends Mock implements SyncWorker {}

class _MockTransferWorker extends Mock implements TransferWorker {}

void main() {
  late _MockDatasource datasource;
  late UserService userService;
  late LaunchRepositoryImpl repository;

  final session = Session(id: 1, userId: 7, createdAt: DateTime(2026, 11), expiresAt: DateTime(2099));

  setUp(() {
    datasource = _MockDatasource();
    userService = UserService();
    repository = LaunchRepositoryImpl(
      datasource: datasource,
      dio: Dio(),
      syncWorker: _MockSyncWorker(),
      transferWorker: _MockTransferWorker(),
      userService: userService,
      shopService: ShopService(),
    );
    when(() => datasource.hasFirstConfig()).thenAnswer((_) async => true);
    when(() => datasource.getActiveSession()).thenAnswer((_) async => session);
    when(() => datasource.getActiveShop()).thenAnswer((_) async => null);
    when(() => datasource.getActiveServer()).thenAnswer((_) async => null);
  });

  LaunchResult? resultOf(Either<Failure, LaunchResult> either) => either.fold((_) => null, (r) => r);

  test('session valide : utilisateur chargé, authentifié', () async {
    when(() => datasource.getActiveUser(7)).thenAnswer(
      (_) async => const User(id: 7, name: 'Awa', username: 'awa', passwordHash: 'h', role: UserRole.cashier),
    );

    expect(resultOf(await repository.initialize()), isA<LaunchAuthenticatedResult>());
    expect(userService.role, UserRole.cashier);
  });

  test('session dont l\'utilisateur est introuvable : non authentifié (sinon boucle avec la garde du routeur)',
      () async {
    when(() => datasource.getActiveUser(7)).thenAnswer((_) async => null);

    expect(resultOf(await repository.initialize()), isA<LaunchUnauthenticatedResult>());
    expect(userService.role, isNull);
  });
}
