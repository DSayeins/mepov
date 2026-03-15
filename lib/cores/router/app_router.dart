// ─────────────────────────────────────────────
//  app_router.dart
//  Routeur simple basé sur Route
// ─────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'app_routes.dart';
import '../../features/launch/views/launch_screen.dart';
import '../../features/auth/view/auth_screen.dart';

// ─────────────────────────────────────────────
//  ROUTEUR
// ─────────────────────────────────────────────

class AppRouter {
  static Route<dynamic>? generateRoute(RouteSettings settings) {
    Widget page;

    switch (settings.name) {
      case AppRoutes.launch:
        page = const LaunchScreen();
        break;

      case AppRoutes.auth:
        page = const AuthScreen();
        break;

      default:
        page = const LaunchScreen();
    }

    return _buildPageRoute(settings, page);
  }

  static PageRouteBuilder<dynamic> _buildPageRoute(RouteSettings settings, Widget page) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 200),
    );
  }
}

// ─────────────────────────────────────────────
//  EXTENSIONS DE NAVIGATION
// ─────────────────────────────────────────────

extension NavigationExtension on BuildContext {
  void navigateTo(String route, {Object? arguments}) {
    Navigator.pushNamed(this, route, arguments: arguments);
  }

  void replaceWith(String route, {Object? arguments}) {
    Navigator.pushReplacementNamed(this, route, arguments: arguments);
  }

  void clearAndNavigate(String route, {Object? arguments}) {
    Navigator.pushNamedAndRemoveUntil(this, route, (route) => false, arguments: arguments);
  }

  void goBack() {
    Navigator.pop(this);
  }

  void goBackToRoot() {
    Navigator.popUntil(this, (route) => route.isFirst);
  }
}
