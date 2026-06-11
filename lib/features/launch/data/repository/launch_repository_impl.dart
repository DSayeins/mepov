import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/network/api_endpoints.dart';
import 'package:mepov/cores/services/server_auth_service.dart';
import 'package:mepov/cores/services/shop_service.dart';
import 'package:mepov/cores/services/token_storage_service.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/sync/sync_worker.dart';
import 'package:mepov/features/launch/data/datasource/launch_local_datasource.dart';
import 'package:mepov/features/launch/domain/models/launch_result.dart';
import 'package:mepov/features/launch/domain/repository/launch_repository.dart';

class LaunchRepositoryImpl implements LaunchRepository {
  LaunchRepositoryImpl({
    required LaunchLocalDatasource datasource,
    required Dio dio,
    required TokenStorageService tokenStorage,
    required SyncWorker syncWorker,
    required ServerAuthService serverAuthService,
    required UserService userService,
    required ShopService shopService,
  })  : _datasource = datasource,
        _dio = dio,
        _tokenStorage = tokenStorage,
        _syncWorker = syncWorker,
        _serverAuthService = serverAuthService,
        _userService = userService,
        _shopService = shopService;

  final LaunchLocalDatasource _datasource;
  final Dio _dio;
  final TokenStorageService _tokenStorage;
  final SyncWorker _syncWorker;
  final ServerAuthService _serverAuthService;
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

      // 3. Peupler UserService depuis la session
      final user = await _datasource.getActiveUser(session.userId);
      if (user != null) _userService.set(user.name, user.role);

      // 4. Peupler ShopService depuis la boutique active
      final shop = await _datasource.getActiveShop();
      if (shop != null) _shopService.setShop(shop.id, shop.name);

      // 5. Récupérer le serveur actif et injecter son URL dans Dio
      final server = await _datasource.getActiveServer();
      if (server != null) _dio.options.baseUrl = server.baseUrl;

      // 6. Vérifier la validité du token ; si expiré, tenter un auto-login silencieux
      final tokenValid = await _validateToken();
      if (!tokenValid && server != null) {
        await _serverAuthService.login();
      }

      // 7. Démarrer le worker de synchronisation en arrière-plan
      _syncWorker.start();
      return const Right(LaunchAuthenticatedResult());
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  /// Retourne `true` si le token en storage est accepté par le serveur.
  /// En cas d'erreur réseau, retourne `true` pour ne pas bloquer l'utilisateur.
  Future<bool> _validateToken() async {
    final hasToken = await _tokenStorage.exists();
    if (!hasToken) return false;
    try {
      await _dio.get(ApiEndpoints.me);
      return true;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await _tokenStorage.delete();
        return false;
      }
      return true;
    }
  }
}
