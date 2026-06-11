import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mepov/cores/router/app_routes.dart';
import 'package:mepov/cores/widgets/app_shell.dart';
import 'package:mepov/features/auth/presentation/views/auth_screen.dart';
import 'package:mepov/features/first_setup/presentation/views/first_setup_screen.dart';
import 'package:mepov/features/launch/presentation/views/launch_screen.dart';
import 'package:mepov/features/movement/presentation/views/movement_screen.dart';
import 'package:mepov/features/product/presentation/bloc/product_bloc.dart';
import 'package:mepov/features/product/presentation/views/product_screen.dart';
import 'package:mepov/features/client/presentation/views/client_screen.dart';
import 'package:mepov/features/credit/presentation/views/credit_screen.dart';
import 'package:mepov/features/dashboard/presentation/views/dashboard_screen.dart';
import 'package:mepov/features/expense/presentation/views/expense_screen.dart';
import 'package:mepov/features/sale/presentation/views/sale_screen.dart';
import 'package:mepov/features/cashier/presentation/views/cashier_screen.dart';
import 'package:mepov/features/server/presentation/views/server_screen.dart';

final appRouter = GoRouter(
  initialLocation: AppRoutes.launch,
  routes: [
    GoRoute(path: AppRoutes.launch, builder: (context, state) => const LaunchScreen()),
    GoRoute(path: AppRoutes.serverConfig, builder: (context, state) => const ServerScreen()),
    GoRoute(path: AppRoutes.auth, builder: (_, _) => const AuthScreen()),
    GoRoute(path: AppRoutes.firstSetup, builder: (_, _) => const FirstSetupScreen()),
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(path: AppRoutes.home, builder: (_, _) => const DashboardScreen()),
        GoRoute(path: AppRoutes.products, builder: (_, _) => const ProductScreen()),
        GoRoute(
          path: AppRoutes.productMovements,
          onExit: (context, _) {
            context.read<ProductBloc>().add(const LoadProductsRequested());
            return true;
          },
          builder: (_, state) => MovementScreen(productId: state.pathParameters['id']!),
        ),
        GoRoute(path: AppRoutes.sales, builder: (_, _) => const SaleScreen()),
        GoRoute(path: AppRoutes.clients, builder: (_, _) => const ClientScreen()),
        GoRoute(path: AppRoutes.credits, builder: (_, _) => const CreditScreen()),
        GoRoute(path: AppRoutes.expenses, builder: (_, _) => const ExpenseScreen()),
        GoRoute(path: AppRoutes.cashier, builder: (_, _) => const CashierScreen()),
        GoRoute(path: AppRoutes.users, builder: (_, _) => const Placeholder()),
      ],
    ),
  ],
);
