import 'package:get_it/get_it.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mepov/features/product/data/datasource/product_local_datasource.dart';
import 'package:mepov/features/product/data/repository/product_repository_impl.dart';
import 'package:mepov/features/product/domain/repository/product_repository.dart';
import 'package:mepov/features/product/data/service/product_export_service.dart';
import 'package:mepov/features/product/domain/usecases/create_product.dart';
import 'package:mepov/features/product/domain/usecases/delete_product.dart';
import 'package:mepov/features/product/domain/usecases/export_products.dart';
import 'package:mepov/features/product/domain/usecases/get_all_products.dart';
import 'package:mepov/features/product/domain/usecases/get_product_stats.dart';
import 'package:mepov/features/product/domain/usecases/update_product.dart';
import 'package:mepov/features/product/presentation/bloc/product_bloc.dart';
import 'package:mepov/features/product/presentation/bloc/product_stats_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerProduct(GetIt sl, Database db) {
  sl.registerLazySingleton<ProductLocalDatasource>(() => ProductLocalDatasource(db));
  sl.registerLazySingleton<ProductExportService>(() => ProductExportService());

  sl.registerLazySingleton<ProductRepository>(() => ProductRepositoryImpl(localDatasource: sl(), exportService: sl()));

  sl.registerLazySingleton(() => GetAllProducts(sl()));
  sl.registerLazySingleton(() => CreateProduct(sl()));
  sl.registerLazySingleton(() => UpdateProduct(sl()));
  sl.registerLazySingleton(() => DeleteProduct(sl()));
  sl.registerLazySingleton(() => ExportProducts(sl()));
  sl.registerLazySingleton(() => GetProductStats(sl()));

  sl.registerFactory(
    () => ProductBloc(
      getAllProducts: sl(),
      createProduct: sl(),
      updateProduct: sl(),
      deleteProduct: sl(),
      exportProducts: sl(),
      activityLogService: sl<ActivityLogService>(),
    ),
  );

  sl.registerFactory(() => ProductStatsBloc(getProductStats: sl()));
}
