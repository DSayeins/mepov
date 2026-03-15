import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/services/di_service.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/features/app/view/bloc/app_bloc.dart';
import 'package:mepov/features/auth/view/bloc/auth_bloc.dart';
import 'package:mepov/features/cashier/view/bloc/cashier_bloc.dart';
import 'package:mepov/features/credit/view/bloc/credit_bloc.dart';
import 'package:mepov/features/customer/view/bloc/customer_bloc.dart';
import 'package:mepov/features/dashboard/view/bloc/dashboard_bloc.dart';
import 'package:mepov/features/expense/view/bloc/expense_bloc.dart';
import 'package:mepov/features/launch/views/bloc/launch_bloc.dart';
import 'package:mepov/features/launch/views/launch_screen.dart';
import 'package:mepov/features/movement/view/bloc/movement_bloc.dart';
import 'package:mepov/features/payment/view/bloc/payment_bloc.dart';
import 'package:mepov/features/products/view/bloc/category_bloc.dart';
import 'package:mepov/features/products/view/bloc/product_bloc.dart';
import 'package:mepov/features/sale/cart/view/bloc/cart_bloc.dart';
import 'package:mepov/features/refund/view/bloc/refund_bloc.dart';
import 'package:mepov/features/sale/home/view/bloc/sale_bloc.dart';
import 'package:mepov/features/sale/product/view/bloc/sale_product_bloc.dart';
import 'package:mepov/features/sale/transaction/view/bloc/transaction_bloc.dart';
import 'package:mepov/features/stats/view/bloc/stats_bloc.dart';
import 'package:mepov/features/transaction_history/view/bloc/transaction_history_bloc.dart';
import 'package:mepov/features/backup/view/bloc/backup_bloc.dart';
import 'package:mepov/features/purchase_order/view/bloc/purchase_order_bloc.dart';
import 'package:mepov/features/supplier/view/bloc/supplier_bloc.dart';
import 'package:mepov/features/user/views/bloc/user_bloc.dart';
import 'package:window_manager/window_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ─── Intercepteurs d'erreurs globaux ────────────────────────────────
  // Capture les exceptions Flutter (widgets, rendering, etc.)
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('══ FlutterError ══════════════════════════');
    debugPrint('${details.exception}');
    debugPrint('${details.stack}');
    debugPrint('══════════════════════════════════════════');
  };
  // Capture les exceptions Dart non gérées hors du widget tree (async, isolates)
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('══ PlatformDispatcher.onError ════════════');
    debugPrint('$error');
    debugPrint('$stack');
    debugPrint('══════════════════════════════════════════');
    return true; // true = erreur gérée, évite le crash de l'isolate
  };

  await windowManager.ensureInitialized();

  // ─── Initialisation du Service Locator ──────────────────────────────
  await DIService.init();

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
        // ─── BLoC Section ─────────────────────────────────────────────
        BlocProvider<DashboardBloc>(create: (_) => DashboardBloc(sl())),
        BlocProvider<ProductBloc>(create: (_) => ProductBloc(sl())),
        BlocProvider<CategoryBloc>(create: (_) => CategoryBloc(sl())),
        BlocProvider<TransactionBloc>(create: (_) => TransactionBloc(sl())),
        BlocProvider<ExpenseBloc>(create: (_) => ExpenseBloc(sl())),
        BlocProvider<CashierBloc>(create: (_) => CashierBloc(sl())),
        BlocProvider<AppBloc>(create: (_) => AppBloc(sl())),
        BlocProvider<PaymentBloc>(create: (_) => PaymentBloc(sl())),
        BlocProvider<CartBloc>(create: (_) => CartBloc()),
        BlocProvider<SaleBloc>(create: (_) => SaleBloc(sl())),
        BlocProvider<TransactionHistoryBloc>(create: (_) => TransactionHistoryBloc(sl())),
        BlocProvider<CustomerBloc>(create: (_) => CustomerBloc(sl())),
        BlocProvider<SaleProductBloc>(create: (_) => SaleProductBloc(sl())),
        BlocProvider<MovementBloc>(create: (_) => MovementBloc(sl())),
        BlocProvider<CreditBloc>(create: (_) => CreditBloc(sl())),
        BlocProvider<RefundBloc>(create: (_) => RefundBloc(sl())),
        BlocProvider<AuthBloc>(create: (_) => AuthBloc(sl())),
        BlocProvider<LaunchBloc>(create: (_) => LaunchBloc(sl())),
        BlocProvider<StatsBloc>(create: (_) => StatsBloc(sl())),
        BlocProvider<UserBloc>(create: (_) => UserBloc(sl())),
        BlocProvider<SupplierBloc>(create: (_) => SupplierBloc(sl())),
        BlocProvider<PurchaseOrderBloc>(create: (_) => PurchaseOrderBloc(sl())),
        BlocProvider<BackupBloc>(create: (_) => BackupBloc(sl())),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mepov',
      theme: appTheme(),
      debugShowCheckedModeBanner: false,
      home: LaunchScreen(),
    );
  }
}
