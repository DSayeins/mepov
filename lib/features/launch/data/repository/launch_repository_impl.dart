import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/services/shop_service.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/sync/sync_worker.dart';
import 'package:mepov/features/launch/data/datasource/launch_local_datasource.dart';
import 'package:mepov/features/transfer/data/service/transfer_worker.dart';
import 'package:mepov/features/launch/domain/models/launch_result.dart';
import 'package:mepov/features/launch/domain/repository/launch_repository.dart';

class LaunchRepositoryImpl implements LaunchRepository {
  LaunchRepositoryImpl({
    required LaunchLocalDatasource datasource,
    required Dio dio,
    required SyncWorker syncWorker,
    required TransferWorker transferWorker,
    required UserService userService,
    required ShopService shopService,
  })  : _datasource = datasource,
        _dio = dio,
        _syncWorker = syncWorker,
        _transferWorker = transferWorker,
        _userService = userService,
        _shopService = shopService;

  final LaunchLocalDatasource _datasource;
  final Dio _dio;
  final SyncWorker _syncWorker;
  final TransferWorker _transferWorker;
  final UserService _userService;
  final ShopService _shopService;

  @override
  Future<Either<Failure, LaunchResult>> initialize() async {
    try {
      // 1. Première utilisation — configuration utilisateur et serveur non effectuée
      final configured = await _datasource.hasFirstConfig();
      if (!configured) return const Right(LaunchFirstConfigResult());

      // 2. Vérifier si une session locale valide existe
      final session = await _datasource.getActiveSession();
      if (session == null) return const Right(LaunchUnauthenticatedResult());

      // 3. Peupler UserService depuis la session. Utilisateur introuvable (supprimé) : session
      // inutilisable ; sans ce retour, la garde du routeur (UserService vide) renverrait au lancement
      // en boucle.
      final user = await _datasource.getActiveUser(session.userId);
      if (user == null) return const Right(LaunchUnauthenticatedResult());
      _userService.set(user.name, user.role, id: user.id);

      // 4. Peupler ShopService depuis la boutique active
      final shop = await _datasource.getActiveShop();
      if (shop != null) _shopService.setShop(shop.id, shop.name);

      // 5. Récupérer le serveur actif et injecter son URL dans Dio
      final server = await _datasource.getActiveServer();
      if (server != null) _dio.options.baseUrl = server.baseUrl;

      // 6. Démarrer les workers en arrière-plan
      _syncWorker.start();
      _transferWorker.start();
      return const Right(LaunchAuthenticatedResult());
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }
}
