import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/router/app_router.dart';
import 'package:mepov/cores/router/app_routes.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/features/cashier/services/closure_guard.dart';
import 'package:mocktail/mocktail.dart';

class _MockClosureGuard extends Mock implements ClosureGuard {}

void main() {
  late UserService userService;
  late _MockClosureGuard closureGuard;

  setUp(() {
    userService = UserService();
    closureGuard = _MockClosureGuard();
    when(() => closureGuard.pending).thenReturn(false);
    sl.registerSingleton<UserService>(userService);
    sl.registerSingleton<ClosureGuard>(closureGuard);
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

  group('session', () {
    test('sans session : toute route du shell renvoie au lancement', () {
      for (final route in [AppRoutes.home, AppRoutes.sales, AppRoutes.serverConfig, '/products/p1/movements']) {
        expect(appRedirect(route), AppRoutes.launch, reason: route);
      }
    });

    test('sans session : lancement, connexion et première configuration restent accessibles', () {
      for (final route in [AppRoutes.launch, AppRoutes.auth, AppRoutes.firstSetup]) {
        expect(appRedirect(route), isNull, reason: route);
      }
    });

    test('avec session : la garde administrateur s\'applique toujours', () {
      userService.set('Caissier', UserRole.cashier);
      expect(appRedirect(AppRoutes.sales), isNull);
      expect(appRedirect(AppRoutes.users), AppRoutes.home);
    });

    test('après déconnexion : de nouveau renvoyé au lancement', () {
      userService.set('Admin', UserRole.admin);
      userService.clear();
      expect(appRedirect(AppRoutes.home), AppRoutes.launch);
    });
  });

  group('clôture en attente', () {
    setUp(() => when(() => closureGuard.pending).thenReturn(true));

    test('caissier comme administrateur : renvoyés à la clôture', () {
      for (final role in [UserRole.cashier, UserRole.admin]) {
        userService.set('Awa', role);
        expect(appRedirect(AppRoutes.sales), AppRoutes.closure, reason: role.name);
        expect(appRedirect(AppRoutes.users), AppRoutes.closure, reason: role.name);
      }
    });

    test('l\'écran de clôture n\'est pas redirigé', () {
      for (final role in [UserRole.cashier, UserRole.admin]) {
        userService.set('Awa', role);
        expect(appRedirect(AppRoutes.closure), isNull, reason: role.name);
      }
    });

    test('routes publiques jamais redirigées', () {
      userService.set('Awa', UserRole.cashier);
      for (final route in publicRoutes) {
        expect(appRedirect(route), isNull, reason: route);
      }
    });

    test('sans session : renvoyé au lancement, pas à la clôture', () {
      expect(appRedirect(AppRoutes.sales), AppRoutes.launch);
    });
  });

  test('pas de clôture en attente : comportement inchangé', () {
    userService.set('Awa', UserRole.cashier);
    expect(appRedirect(AppRoutes.sales), isNull);
    expect(appRedirect(AppRoutes.closure), isNull);
    expect(appRedirect(AppRoutes.users), AppRoutes.home);
  });
}
