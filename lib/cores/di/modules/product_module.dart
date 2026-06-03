import 'package:get_it/get_it.dart';
import 'package:mepov/features/product/data/datasource/product_local_datasource.dart';
import 'package:mepov/features/product/data/datasource/product_remote_datasource.dart';
import 'package:mepov/features/product/data/repository/product_repository_impl.dart';
import 'package:mepov/features/product/domain/repository/product_repository.dart';
import 'package:mepov/features/product/domain/usecases/create_product.dart';
import 'package:mepov/features/product/domain/usecases/delete_product.dart';
import 'package:mepov/features/product/domain/usecases/get_all_products.dart';
import 'package:mepov/features/product/domain/usecases/update_product.dart';
import 'package:mepov/features/product/presentation/bloc/product_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerProduct(GetIt sl, Database db) {
  sl.registerLazySingleton<ProductLocalDatasource>(() => ProductLocalDatasource(db));
  sl.registerLazySingleton<ProductRemoteDatasource>(() => ProductRemoteDatasource(dio: sl()));

  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(remoteDatasource: sl(), localDatasource: sl()),
  );

  sl.registerLazySingleton(() => GetAllProducts(sl()));
  sl.registerLazySingleton(() => CreateProduct(sl()));
  sl.registerLazySingleton(() => UpdateProduct(sl()));
  sl.registerLazySingleton(() => DeleteProduct(sl()));

  sl.registerFactory(
    () => ProductBloc(
      getAllProducts: sl(),
      createProduct: sl(),
      updateProduct: sl(),
      deleteProduct: sl(),
    ),
  );
}
