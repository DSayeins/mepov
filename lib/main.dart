import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/features/app/controller/app_controller.dart';
import 'package:mepov/features/app/view/app_screen.dart';
import 'package:mepov/features/app/view/bloc/app_bloc.dart';
import 'package:mepov/features/cashier/controller/cashier_controller.dart';
import 'package:mepov/features/cashier/view/bloc/cashier_bloc.dart';
import 'package:mepov/features/customer/controller/customer_controller.dart';
import 'package:mepov/features/customer/view/bloc/customer_bloc.dart';
import 'package:mepov/features/dashboard/controller/dashboard_controller.dart';
import 'package:mepov/features/dashboard/view/bloc/dashboard_bloc.dart';
import 'package:mepov/features/entry/controller/entry_controller.dart';
import 'package:mepov/features/entry/view/bloc/entry_bloc.dart';
import 'package:mepov/features/exit/controller/exit_controller.dart';
import 'package:mepov/features/exit/view/bloc/exit_bloc.dart';
import 'package:mepov/features/expense/controller/expense_controller.dart';
import 'package:mepov/features/expense/view/bloc/expense_bloc.dart';
import 'package:mepov/features/payment/controller/payment_controller.dart';
import 'package:mepov/features/payment/view/bloc/payment_bloc.dart';
import 'package:mepov/features/products/controller/product_controller.dart';
import 'package:mepov/features/products/view/bloc/product_bloc.dart';
import 'package:mepov/features/sale/cart/controller/cart_controller.dart';
import 'package:mepov/features/sale/cart/view/bloc/cart_bloc.dart';
import 'package:mepov/features/sale/home/controller/sale_controller.dart';
import 'package:mepov/features/sale/home/view/bloc/sale_bloc.dart';
import 'package:mepov/features/sale/product/controller/sale_product_controller.dart';
import 'package:mepov/features/sale/product/view/bloc/sale_product_bloc.dart';
import 'package:mepov/features/sale/transaction/controller/transaction_controller.dart';
import 'package:mepov/features/sale/transaction/view/bloc/transaction_bloc.dart';
import 'package:mepov/features/transaction_history/controller/transaction_history_controller.dart';
import 'package:mepov/features/transaction_history/view/bloc/transaction_history_bloc.dart';
import 'package:window_manager/window_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();

  WindowOptions options = const WindowOptions(
    minimumSize: Size(1366, 720),
  );

  windowManager.waitUntilReadyToShow(options, () async {
    await windowManager.setTitle('Mepov');
    await windowManager.maximize();
    await windowManager.show();
    await windowManager.focus();
  });

  runApp(
    MultiBlocProvider(
      providers: [
        RepositoryProvider<ProductController>(
            create: (context) => ProductController()),

        RepositoryProvider<TransactionController>(
            create: (context) => TransactionController()),

        RepositoryProvider<DashboardController>(
            create: (_) => DashboardController()),

        RepositoryProvider<AppController>(create: (_) => AppController()),

        RepositoryProvider<CashierController>(
            create: (_) => CashierController()),

        RepositoryProvider<ExpenseController>(
            create: (_) => ExpenseController()),

        RepositoryProvider<ProductController>(
            create: (_) => ProductController()),

        RepositoryProvider<ProductController>(
            create: (_) => ProductController()),

        RepositoryProvider<EntryController>(create: (_) => EntryController()),
        RepositoryProvider<ExitController>(create: (_) => ExitController()),
        RepositoryProvider<AppController>(create: (_) => AppController()),
        RepositoryProvider<CartController>(create: (_) => CartController()),
        RepositoryProvider<SaleController>(create: (_) => SaleController()),
        RepositoryProvider<PaymentController>(
            create: (_) => PaymentController()),
        RepositoryProvider<TransactionHistoryController>(
            create: (_) => TransactionHistoryController()),
        RepositoryProvider<CustomerController>(
            create: (_) => CustomerController()),
        RepositoryProvider<SaleProductController>(
            create: (_) => SaleProductController()),

        // bloc section
        BlocProvider<DashboardBloc>(
          create: (context) => DashboardBloc(context.read()),
        ),
        BlocProvider<ProductBloc>(
            create: (context) => ProductBloc(context.read())),
        BlocProvider<TransactionBloc>(
            create: (context) => TransactionBloc(context.read())),
        BlocProvider<ExpenseBloc>(
            create: (context) => ExpenseBloc(context.read())),
        BlocProvider<CashierBloc>(
            create: (context) => CashierBloc(context.read())),
        BlocProvider<EntryBloc>(create: (context) => EntryBloc(context.read())),
        BlocProvider<ExitBloc>(create: (context) => ExitBloc(context.read())),
        BlocProvider<AppBloc>(create: (context) => AppBloc(context.read())),
        BlocProvider<PaymentBloc>(
            create: (context) => PaymentBloc(context.read())),
        BlocProvider<CartBloc>(create: (_) => CartBloc()),
        BlocProvider<SaleBloc>(create: (context) => SaleBloc(context.read())),
        BlocProvider<TransactionHistoryBloc>(
            create: (context) => TransactionHistoryBloc(context.read())),
        BlocProvider<CustomerBloc>(
            create: (context) => CustomerBloc(context.read())),
        BlocProvider<SaleProductBloc>(
            create: (context) => SaleProductBloc(context.read())),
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
