import 'package:get_it/get_it.dart';
import 'package:mepov/features/promotion/data/datasource/promotion_local_datasource.dart';
import 'package:mepov/features/promotion/data/repository/promotion_repository_impl.dart';
import 'package:mepov/features/promotion/domain/repository/promotion_repository.dart';
import 'package:mepov/features/promotion/domain/usecases/create_promotion.dart';
import 'package:mepov/features/promotion/domain/usecases/delete_promotion.dart';
import 'package:mepov/features/promotion/domain/usecases/get_active_promotion_for_product.dart';
import 'package:mepov/features/promotion/domain/usecases/get_promotions.dart';
import 'package:mepov/features/promotion/presentation/bloc/promotion_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerPromotion(GetIt sl, Database db) {
  sl.registerLazySingleton<PromotionLocalDatasource>(() => PromotionLocalDatasource(db));
  sl.registerLazySingleton<PromotionRepository>(() => PromotionRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetPromotions(sl()));
  sl.registerLazySingleton(() => CreatePromotion(sl()));
  sl.registerLazySingleton(() => DeletePromotion(sl()));
  sl.registerLazySingleton(() => GetActivePromotionForProduct(sl()));
  sl.registerFactory(
    () => PromotionBloc(
      getPromotions: sl(),
      createPromotion: sl(),
      deletePromotion: sl(),
      activityLogService: sl(),
    ),
  );
}
