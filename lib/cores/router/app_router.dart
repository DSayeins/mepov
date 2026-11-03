import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/router/app_destinations.dart';
import 'package:mepov/cores/router/app_routes.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/widgets/app_shell.dart';
import 'package:mepov/features/auth/presentation/views/auth_screen.dart';
import 'package:mepov/features/backup/presentation/views/backup_screen.dart';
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
import 'package:mepov/features/cashier/presentation/views/closure_screen.dart';
import 'package:mepov/features/cashier/services/closure_guard.dart';
import 'package:mepov/features/server/presentation/views/server_screen.dart';
import 'package:mepov/features/transfer/presentation/views/transfer_screen.dart';
import 'package:mepov/features/log/presentation/views/log_screen.dart';
import 'package:mepov/features/promotion/presentation/views/promotion_screen.dart';
import 'package:mepov/features/user/presentation/views/user_screen.dart';

/// Routes accessibles sans session : le lancement décide ensuite (première configuration ou connexion).
const publicRoutes = {AppRoutes.launch, AppRoutes.auth, AppRoutes.firstSetup};

/// Renvoie un non-admin qui demande une route d'administration (`appDestinations`, sous-écrans compris)
/// au tableau de bord ; la barre latérale masque ces routes, le routeur les protège.
String? adminOnlyRedirect(String location) =>
    (destinationOf(location)?.adminOnly ?? false) && !sl<UserService>().isAdmin ? AppRoutes.home : null;

/// Sans session (UserService vide : jamais connecté, ou déconnecté), toute route du shell renvoie au
/// lancement ; avec session, une caisse de la veille non clôturée renvoie à la clôture, quel que soit le
/// rôle, puis la garde administrateur s'applique.
String? appRedirect(String location) {
  if (publicRoutes.contains(location)) return null;
  if (sl<UserService>().role == null) return AppRoutes.launch;
  if (sl<ClosureGuard>().pending && location != AppRoutes.closure) return AppRoutes.closure;
  return adminOnlyRedirect(location);
}

final appRouter = GoRouter(
  initialLocation: AppRoutes.launch,
  // Réévalue la redirection quand l'état de la clôture change (validation, passage de minuit).
  refreshListenable: sl<ClosureGuard>(),
  redirect: (_, state) => appRedirect(state.matchedLocation),
  routes: [
    GoRoute(path: AppRoutes.launch, builder: (context, state) => const LaunchScreen()),
    GoRoute(path: AppRoutes.auth, builder: (_, _) => const AuthScreen()),
    GoRoute(path: AppRoutes.firstSetup, builder: (_, _) => const FirstSetupScreen()),
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(path: AppRoutes.home, builder: (_, _) => const DashboardScreen()),
        GoRoute(
          path: AppRoutes.products,
          builder: (_, state) => ProductScreen(
            lowStockOnly: state.uri.queryParameters[AppRoutes.lowStockParam] == AppRoutes.lowStockValue,
          ),
        ),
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
        GoRoute(path: AppRoutes.closure, builder: (_, _) => const ClosureScreen()),
        GoRoute(path: AppRoutes.cashier, builder: (_, _) => const CashierScreen()),
        GoRoute(path: AppRoutes.transfers, builder: (_, _) => const TransferScreen()),
        GoRoute(path: AppRoutes.users, builder: (_, _) => const UserScreen()),
        GoRoute(path: AppRoutes.logs, builder: (_, _) => const LogScreen()),
        GoRoute(path: AppRoutes.promotions, builder: (_, _) => const PromotionScreen()),
        GoRoute(path: AppRoutes.backup, builder: (_, _) => const BackupScreen()),
        GoRoute(path: AppRoutes.serverConfig, builder: (_, _) => const ServerScreen()),
      ],
    ),
  ],
);
