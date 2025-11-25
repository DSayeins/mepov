import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/features/app/controller/app_controller.dart';
import 'package:mepov/features/app/view/bloc/app_bloc.dart';
import 'package:mepov/features/cashier/controller/cashier_controller.dart';
import 'package:mepov/features/cashier/view/bloc/cashier_bloc.dart';
import 'package:mepov/features/credit/controller/credit_controller.dart';
import 'package:mepov/features/credit/view/bloc/credit_bloc.dart';
import 'package:mepov/features/customer/controller/customer_controller.dart';
import 'package:mepov/features/customer/view/bloc/customer_bloc.dart';
import 'package:mepov/features/dashboard/controller/dashboard_controller.dart';
import 'package:mepov/features/dashboard/view/bloc/dashboard_bloc.dart';
import 'package:mepov/features/expense/controller/expense_controller.dart';
import 'package:mepov/features/expense/view/bloc/expense_bloc.dart';
import 'package:mepov/features/launch/controller/launch_controller.dart';
import 'package:mepov/features/launch/views/bloc/launch_bloc.dart';
import 'package:mepov/features/launch/views/launch_screen.dart';
import 'package:mepov/features/movement/controller/movement_controller.dart';
import 'package:mepov/features/movement/view/bloc/movement_bloc.dart';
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
import 'package:mepov/features/auth/controller/auth_controller.dart';
import 'package:mepov/features/auth/view/bloc/auth_bloc.dart';
import 'package:mepov/features/user/controller/user_controller.dart';
import 'package:mepov/features/user/views/bloc/user_bloc.dart';
import 'package:window_manager/window_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();

  WindowOptions options = const WindowOptions(minimumSize: Size(1366, 720));

  windowManager.waitUntilReadyToShow(options, () async {
    await windowManager.setTitle('Mepov');
    await windowManager.maximize();
    await windowManager.show();
    await windowManager.focus();
  });

  runApp(
    MultiBlocProvider(
      providers: [
        RepositoryProvider<ProductController>(create: (context) => ProductController()),
        RepositoryProvider<TransactionController>(create: (context) => TransactionController()),
        RepositoryProvider<DashboardController>(create: (_) => DashboardController()),
        RepositoryProvider<AppController>(create: (_) => AppController()),
        RepositoryProvider<CashierController>(create: (_) => CashierController()),
        RepositoryProvider<ExpenseController>(create: (_) => ExpenseController()),
        RepositoryProvider<ProductController>(create: (_) => ProductController()),
        RepositoryProvider<ProductController>(create: (_) => ProductController()),
        RepositoryProvider<AppController>(create: (_) => AppController()),
        RepositoryProvider<CartController>(create: (_) => CartController()),
        RepositoryProvider<SaleController>(create: (_) => SaleController()),
        RepositoryProvider<PaymentController>(create: (_) => PaymentController()),
        RepositoryProvider<TransactionHistoryController>(create: (_) => TransactionHistoryController()),
        RepositoryProvider<CustomerController>(create: (_) => CustomerController()),
        RepositoryProvider<SaleProductController>(create: (_) => SaleProductController()),
        RepositoryProvider<MovementController>(create: (_) => MovementController()),
        RepositoryProvider<CreditController>(create: (_) => CreditController()),
        RepositoryProvider<AuthController>(create: (_) => AuthController()),
        RepositoryProvider<LaunchController>(create: (_) => LaunchController()),
        RepositoryProvider<UserController>(create: (_) => UserController()),

        // bloc section
        BlocProvider<DashboardBloc>(create: (context) => DashboardBloc(context.read())),
        BlocProvider<ProductBloc>(create: (context) => ProductBloc(context.read())),
        BlocProvider<TransactionBloc>(create: (context) => TransactionBloc(context.read())),
        BlocProvider<ExpenseBloc>(create: (context) => ExpenseBloc(context.read())),
        BlocProvider<CashierBloc>(create: (context) => CashierBloc(context.read())),
        BlocProvider<AppBloc>(create: (context) => AppBloc(context.read())),
        BlocProvider<PaymentBloc>(create: (context) => PaymentBloc(context.read())),
        BlocProvider<CartBloc>(create: (_) => CartBloc()),
        BlocProvider<SaleBloc>(create: (context) => SaleBloc(context.read())),
        BlocProvider<TransactionHistoryBloc>(create: (context) => TransactionHistoryBloc(context.read())),
        BlocProvider<CustomerBloc>(create: (context) => CustomerBloc(context.read())),
        BlocProvider<SaleProductBloc>(create: (context) => SaleProductBloc(context.read())),
        BlocProvider<MovementBloc>(create: (context) => MovementBloc(context.read())),
        BlocProvider<CreditBloc>(create: (context) => CreditBloc(context.read())),
        BlocProvider<AuthBloc>(create: (context) => AuthBloc(context.read())),
        BlocProvider<LaunchBloc>(create: (context) => LaunchBloc(context.read())),
        BlocProvider<UserBloc>(create: (context) => UserBloc(context.read())),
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
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal), useMaterial3: true),
      debugShowCheckedModeBanner: false,
      home: const LaunchScreen(),
    );
  }
}
