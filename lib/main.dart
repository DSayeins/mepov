import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/features/app/controller/app_controller.dart';
import 'package:mepov/features/app/view/bloc/app_bloc.dart';
import 'package:mepov/features/bring_back/presentation/bloc/bring_back_bloc.dart';
import 'package:mepov/features/_bloc/bring_back_add/bring_back_add_bloc.dart';
import 'package:mepov/features/dashboard/controller/dashboard_controller.dart';
import 'package:mepov/features/sale/cart/presentation/bloc/cart_bloc.dart';
import 'package:mepov/features/cash_register/presentation/bloc/cashier_bloc.dart';
import 'package:mepov/features/_bloc/cash_register_history/cash_register_history__bloc.dart';
import 'package:mepov/features/dashboard/view/bloc/dashboard_bloc.dart';
import 'package:mepov/features/sale/payment/presentation/bloc/payment_bloc.dart';
import 'package:mepov/features/products/presentation/bloc/product_bloc.dart';
import 'package:mepov/features/sale/home/presentation/bloc/sale_bloc.dart';
import 'package:mepov/features/setting/presentation/bloc/setting_bloc.dart';
import 'package:mepov/features/expense/presentation/bloc/expense_bloc.dart';
import 'package:mepov/features/stock_history/presentation/bloc/stock_history_bloc.dart';
import 'package:mepov/features/bring_back/data/bring_back_repo_impl.dart';
import 'package:mepov/features/sale/cart/data/cart_repo_impl.dart';
import 'package:mepov/features/cash_register/controller/cashier_controller.dart';
import 'package:mepov/features/sale/payment/controller/payment_repo_impl.dart';
import 'package:mepov/features/products/data/product_repository_impl.dart';
import 'package:mepov/features/expense/data/expense_controller.dart';
import 'package:mepov/features/stock_history/data/stock_history_repo_impl.dart';
import 'package:mepov/features/stocks/data/stock_repo_impl.dart';
import 'package:mepov/features/bring_back/domain/usecases/bring_back_delete.dart';
import 'package:mepov/features/bring_back/domain/usecases/bring_back_get_all.dart';
import 'package:mepov/features/bring_back/domain/usecases/bring_back_get_by_id.dart';
import 'package:mepov/features/bring_back/domain/usecases/bring_back_store.dart';
import 'package:mepov/features/bring_back/domain/usecases/bring_back_update.dart';
import 'package:mepov/features/sale/cart/domain/usecases/cart_get_all_by_payment.dart';
import 'package:mepov/features/cash_register/domain/usecases/cash_register_get_all.dart';
import 'package:mepov/features/cash_register/domain/usecases/cash_register_get_last.dart';
import 'package:mepov/features/sale/payment/domain/usecases/payment_get_all.dart';
import 'package:mepov/features/sale/payment/domain/usecases/payment_save.dart';
import 'package:mepov/features/products/domain/usecases/product_delete.dart';
import 'package:mepov/features/products/domain/usecases/product_get_all.dart';
import 'package:mepov/features/products/domain/usecases/product_store.dart';
import 'package:mepov/features/products/domain/usecases/product_update.dart';
import 'package:mepov/features/stocks/domain/usecases/stock_add.dart';
import 'package:mepov/features/stocks/domain/usecases/stock_get_all.dart';
import 'package:mepov/features/stock_history/domain/usecases/stock_history_get_all.dart';
import 'package:mepov/features/app/view/app_screen.dart';
import 'package:mepov/features/stocks/domain/usecases/stock_retrieve.dart';
import 'package:mepov/features/stocks/presentation/bloc/stock_bloc.dart';
import 'package:window_manager/window_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();

  WindowOptions options = const WindowOptions(
    minimumSize: Size(1366, 720),
  );

  windowManager.waitUntilReadyToShow(options, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AppBloc()..add(OnDisplayDashboard()),
        ),

        RepositoryProvider<ProductRepositoryImpl>(
            create: (context) => ProductRepositoryImpl()),
        RepositoryProvider<BringBackRepoImpl>(
            create: (context) => BringBackRepoImpl()),
        RepositoryProvider<StockRepoImpl>(create: (context) => StockRepoImpl()),
        RepositoryProvider<StockHistoryRepoImpl>(
            create: (context) => StockHistoryRepoImpl()),
        RepositoryProvider<PaymentRepoImpl>(
            create: (context) => PaymentRepoImpl()),

        RepositoryProvider<DashboardController>(
            create: (_) => DashboardController()),
        RepositoryProvider<AppController>(create: (_) => AppController()),
        RepositoryProvider<CashierController>(
            create: (_) => CashierController()),
        RepositoryProvider<ExpenseController>(
            create: (_) => ExpenseController()),

        // products usecases
        RepositoryProvider<ProductGetAll>(create: (context) {
          final repo = context.read<ProductRepositoryImpl>();
          return ProductGetAll(repo);
        }),
        RepositoryProvider<ProductUpdate>(create: (context) {
          final repo = context.read<ProductRepositoryImpl>();
          return ProductUpdate(repo);
        }),
        RepositoryProvider<ProductStore>(create: (context) {
          final repo = context.read<ProductRepositoryImpl>();
          return ProductStore(repo);
        }),
        RepositoryProvider<ProductDelete>(create: (context) {
          final repo = context.read<ProductRepositoryImpl>();
          return ProductDelete(repo);
        }),

        // stock usecases
        RepositoryProvider<StockGetAll>(create: (context) {
          final repo = context.read<StockRepoImpl>();

          return StockGetAll(repo);
        }),
        RepositoryProvider<StockAdd>(create: (context) {
          final repo = context.read<StockRepoImpl>();

          return StockAdd(repo);
        }),
        RepositoryProvider<StockRetrieve>(create: (context) {
          final repo = context.read<StockRepoImpl>();

          return StockRetrieve(repo);
        }),

        // stock history usecases
        RepositoryProvider<StockHistoryGetAll>(create: (context) {
          final repo = context.read<StockHistoryRepoImpl>();
          return StockHistoryGetAll(repo);
        }),
        BlocProvider<StockHistoryBloc>(create: (context) {
          final fetchAll = context.read<StockHistoryGetAll>();
          return StockHistoryBloc(
            fetchAll: fetchAll,
          );
        }),

        // payment usecases
        RepositoryProvider<PaymentSave>(create: (context) {
          final repo = context.read<PaymentRepoImpl>();
          return PaymentSave(repo);
        }),
        RepositoryProvider<PaymentGetAll>(create: (context) {
          final repo = context.read<PaymentRepoImpl>();
          return PaymentGetAll(repo);
        }),

        // cart usecases
        RepositoryProvider<CartRepoImpl>(create: (context) => CartRepoImpl()),
        RepositoryProvider<CartGetAllByPayment>(create: (context) {
          final repo = context.read<CartRepoImpl>();
          return CartGetAllByPayment(repo);
        }),

        // bring back usecases
        RepositoryProvider<BringBackGetAll>(create: (context) {
          final repo = context.read<BringBackRepoImpl>();
          return BringBackGetAll(repo: repo);
        }),
        RepositoryProvider<BringBackGetById>(create: (context) {
          final repo = context.read<BringBackRepoImpl>();
          return BringBackGetById(repo: repo);
        }),
        RepositoryProvider<BringBackStore>(create: (context) {
          final repo = context.read<BringBackRepoImpl>();
          return BringBackStore(repo: repo);
        }),
        RepositoryProvider<BringBackUpdate>(create: (context) {
          final repo = context.read<BringBackRepoImpl>();
          return BringBackUpdate(repo: repo);
        }),
        RepositoryProvider<BringBackDelete>(create: (context) {
          final repo = context.read<BringBackRepoImpl>();
          return BringBackDelete(repo: repo);
        }),

        // bloc section
        BlocProvider<DashboardBloc>(
          create: (context) => DashboardBloc(context.read()),
        ),
        BlocProvider<CashRegisterHistoryBloc>(create: (context) {
          final getAll = context.read<CashRegisterGetAll>();
          final last = context.read<CashRegisterGetLast>();
          return CashRegisterHistoryBloc(getAll: getAll, last: last);
        }),
        BlocProvider<ProductBloc>(create: (context) {
          final getAll = context.read<ProductGetAll>();
          final update = context.read<ProductUpdate>();
          final store = context.read<ProductStore>();
          final delete = context.read<ProductDelete>();

          return ProductBloc(
            getAll,
            update,
            store,
            delete,
          );
        }),
        BlocProvider<PaymentBloc>(create: (context) {
          final salePayment = context.read<PaymentSave>();
          final paymentGetAll = context.read<PaymentGetAll>();

          return PaymentBloc(
            salePayment,
            paymentGetAll,
          );
        }),
        BlocProvider<BringBackAddBloc>(create: (context) {
          final productGetAll = context.read<ProductGetAll>();
          final cashRegisterLast = context.read<CashRegisterGetLast>();

          return BringBackAddBloc(
              productGetAll: productGetAll, registerGetLast: cashRegisterLast);
        }),
        BlocProvider<BringBackBloc>(create: (context) {
          final getAll = context.read<BringBackGetAll>();
          final getById = context.read<BringBackGetById>();
          final store = context.read<BringBackStore>();
          final update = context.read<BringBackUpdate>();
          final delete = context.read<BringBackDelete>();

          return BringBackBloc(
            getAll: getAll,
            backGetById: getById,
            store: store,
            update: update,
            delete: delete,
          );
        }),
        BlocProvider<CartBloc>(create: (context) {
          final getAllByPayment = context.read<CartGetAllByPayment>();
          return CartBloc(getAllByPayment);
        }),
        BlocProvider<ExpenseBloc>(
            create: (context) => ExpenseBloc(context.read())),
        BlocProvider<CashierBloc>(
            create: (context) => CashierBloc(context.read())),
        BlocProvider<SettingBloc>(create: (_) => SettingBloc()),
        BlocProvider<StockBloc>(create: (context) {
          final getAll = context.read<StockGetAll>();
          final add = context.read<StockAdd>();
          final retrieve = context.read<StockRetrieve>();

          return StockBloc(
            getAll,
            add,
            retrieve,
          );
        }),
        BlocProvider<SaleBloc>(create: (context) {
          final fetchProductList = context.read<StockGetAll>();
          return SaleBloc(fetchProductList);
        }),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mepov',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const AppScreen(),
    );
  }
}
