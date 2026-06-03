import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mepov/cores/router/app_routes.dart';
import 'package:mepov/cores/widgets/app_shell.dart';
import 'package:mepov/features/auth/presentation/views/auth_screen.dart';
import 'package:mepov/features/launch/presentation/views/launch_screen.dart';
import 'package:mepov/features/server/presentation/views/server_screen.dart';

final appRouter = GoRouter(
  initialLocation: AppRoutes.launch,
  routes: [
    GoRoute(path: AppRoutes.launch, builder: (context, state) => const LaunchScreen()),
    GoRoute(path: AppRoutes.serverConfig, builder: (context, state) => const ServerScreen()),
    GoRoute(path: AppRoutes.login, builder: (context, state) => const AuthScreen()),
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(path: AppRoutes.home, builder: (_, _) => const Placeholder()),
        GoRoute(path: AppRoutes.products, builder: (_, _) => const Placeholder()),
        GoRoute(path: AppRoutes.sales, builder: (_, _) => const Placeholder()),
        GoRoute(path: AppRoutes.credits, builder: (_, _) => const Placeholder()),
        GoRoute(path: AppRoutes.expenses, builder: (_, _) => const Placeholder()),
        GoRoute(path: AppRoutes.cashier, builder: (_, _) => const Placeholder()),
        GoRoute(path: AppRoutes.users, builder: (_, _) => const Placeholder()),
      ],
    ),
  ],
);
