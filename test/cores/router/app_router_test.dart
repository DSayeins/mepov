import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/router/app_router.dart';
import 'package:mepov/cores/router/app_routes.dart';
import 'package:mepov/cores/services/user_service.dart';

void main() {
  late UserService userService;

  setUp(() {
    userService = UserService();
    sl.registerSingleton<UserService>(userService);
  });

  tearDown(() => sl.reset());

  const admin = [AppRoutes.cashier, AppRoutes.users, AppRoutes.logs, AppRoutes.backup];

  test('admin : toutes les routes sont accessibles', () {
    userService.set('Admin', UserRole.admin);
    for (final route in [...admin, AppRoutes.sales]) {
      expect(adminOnlyRedirect(route), isNull, reason: route);
    }
  });

  test('non-admin : routes d\'administration renvoyées au tableau de bord', () {
    userService.set('Caissier', UserRole.cashier);
    for (final route in admin) {
      expect(adminOnlyRedirect(route), AppRoutes.home, reason: route);
    }
  });

  test('non-admin : les autres routes restent accessibles', () {
    userService.set('Caissier', UserRole.cashier);
    for (final route in [AppRoutes.home, AppRoutes.sales, AppRoutes.expenses, AppRoutes.launch, AppRoutes.auth]) {
      expect(adminOnlyRedirect(route), isNull, reason: route);
    }
  });
}
