import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/features/app/controller/app_controller.dart';
import 'package:mepov/features/app/view/bloc/app_bloc.dart';
import 'package:mepov/features/refund/presentation/bloc/refund_bloc.dart';
import 'package:mepov/features/dashboard/controller/dashboard_controller.dart';
import 'package:mepov/features/cash_register/view/bloc/cashier_bloc.dart';
import 'package:mepov/features/dashboard/view/bloc/dashboard_bloc.dart';
import 'package:mepov/features/payment/view/bloc/payment_bloc.dart';
import 'package:mepov/features/products/view/bloc/product_bloc.dart';
import 'package:mepov/features/expense/view/bloc/expense_bloc.dart';
import 'package:mepov/features/refund/controller/refund_controller.dart';
import 'package:mepov/features/cash_register/controller/cashier_controller.dart';
import 'package:mepov/features/payment/controller/payment_controller.dart';
import 'package:mepov/features/products/controller/product_controller.dart';
import 'package:mepov/features/expense/controller/expense_controller.dart';
import 'package:mepov/features/stock/controller/stock_controller.dart';
import 'package:mepov/features/app/view/app_screen.dart';
import 'package:mepov/features/stock/presentation/bloc/stock_bloc.dart';
import 'package:mepov/features/stock_history/entry/controller/entry_controller.dart';
import 'package:mepov/features/stock_history/entry/view/bloc/entry_bloc.dart';
import 'package:mepov/features/stock_history/exit/controller/exit_controller.dart';
import 'package:mepov/features/stock_history/exit/view/bloc/exit_bloc.dart';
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
        BlocProvider(
          create: (_) => AppBloc()..add(OnDisplayDashboard()),
        ),

        RepositoryProvider<ProductController>(
            create: (context) => ProductController()),

        RepositoryProvider<RefundController>(
            create: (context) => RefundController()),

        RepositoryProvider<StockController>(
            create: (context) => StockController()),

        RepositoryProvider<PaymentController>(
            create: (context) => PaymentController()),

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

        // bloc section
        BlocProvider<DashboardBloc>(
          create: (context) => DashboardBloc(context.read()),
        ),

        BlocProvider<ProductBloc>(
            create: (context) => ProductBloc(context.read())),

        BlocProvider<PaymentBloc>(
            create: (context) => PaymentBloc(context.read())),

        BlocProvider<RefundBloc>(
            create: (context) => RefundBloc(context.read())),

        BlocProvider<ExpenseBloc>(
            create: (context) => ExpenseBloc(context.read())),

        BlocProvider<CashierBloc>(
            create: (context) => CashierBloc(context.read())),

        BlocProvider<StockBloc>(create: (context) => StockBloc(context.read())),
        BlocProvider<EntryBloc>(create: (context) => EntryBloc(context.read())),
        BlocProvider<ExitBloc>(create: (context) => ExitBloc(context.read())),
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
