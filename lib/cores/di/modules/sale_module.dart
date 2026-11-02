import 'package:get_it/get_it.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mepov/features/sale/data/datasource/sale_local_datasource.dart';
import 'package:mepov/features/sale/data/repository/sale_repository_impl.dart';
import 'package:mepov/features/sale/data/service/sale_export_service.dart';
import 'package:mepov/features/sale/data/service/sale_ticket_service.dart';
import 'package:mepov/features/sale/data/service/sale_ticket_settings.dart';
import 'package:mepov/features/sale/domain/repository/sale_repository.dart';
import 'package:mepov/features/sale/domain/usecases/create_sale.dart';
import 'package:mepov/features/sale/domain/usecases/export_sale_product_summary.dart';
import 'package:mepov/features/sale/domain/usecases/export_sales.dart';
import 'package:mepov/features/sale/domain/usecases/get_sale_items.dart';
import 'package:mepov/features/sale/domain/usecases/get_sales_by_shop.dart';
import 'package:mepov/features/sale/domain/usecases/print_sale_ticket.dart';
import 'package:mepov/features/sale/presentation/bloc/sale_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void registerSale(GetIt sl, Database db) {
  sl.registerLazySingleton<SaleLocalDatasource>(() => SaleLocalDatasource(db));
  sl.registerLazySingleton<SaleExportService>(() => SaleExportService());
  sl.registerLazySingleton<SaleTicketService>(() => SaleTicketService(sl()));
  sl.registerLazySingleton<SaleTicketSettings>(() => SaleTicketSettings(sl()));

  sl.registerLazySingleton<SaleRepository>(
    () => SaleRepositoryImpl(localDatasource: sl(), exportService: sl(), ticketService: sl(), userService: sl()),
  );

  sl.registerLazySingleton(() => GetSalesByShop(sl()));
  sl.registerLazySingleton(() => GetSaleItems(sl()));
  sl.registerLazySingleton(() => CreateSale(sl()));
  sl.registerLazySingleton(() => ExportSales(sl()));
  sl.registerLazySingleton(() => ExportSaleProductSummary(sl()));
  sl.registerLazySingleton(() => PrintSaleTicket(sl()));

  sl.registerFactory(
    () => SaleBloc(
      getSalesByShop: sl(),
      getSaleItems: sl(),
      createSale: sl(),
      exportSales: sl(),
      exportSaleProductSummary: sl(),
      printSaleTicket: sl(),
      activityLogService: sl<ActivityLogService>(),
    ),
  );
}
