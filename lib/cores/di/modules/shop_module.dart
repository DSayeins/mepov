import 'package:get_it/get_it.dart';
import 'package:mepov/features/shop/data/datasource/shop_local_datasource.dart';
import 'package:mepov/features/shop/data/datasource/shop_remote_datasource.dart';
import 'package:mepov/features/shop/data/repository/shop_repository_impl.dart';
import 'package:mepov/features/shop/domain/repository/shop_repository.dart';
import 'package:mepov/features/shop/domain/usecases/get_all_shops.dart';
import 'package:mepov/features/shop/domain/usecases/select_shop.dart';
import 'package:mepov/features/shop/presentation/bloc/shop_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerShop(GetIt sl, Database db) {
  sl.registerLazySingleton<ShopLocalDatasource>(() => ShopLocalDatasource(db));
  sl.registerLazySingleton<ShopRemoteDatasource>(() => ShopRemoteDatasource(dio: sl()));

  sl.registerLazySingleton<ShopRepository>(
    () => ShopRepositoryImpl(remoteDatasource: sl(), localDatasource: sl(), dio: sl()),
  );

  sl.registerLazySingleton(() => GetAllShops(sl()));
  sl.registerLazySingleton(() => SelectShop(sl()));

  sl.registerFactory(() => ShopBloc(getAllShops: sl(), selectShop: sl()));
}
