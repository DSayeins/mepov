import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/router/app_destinations.dart';
import 'package:mepov/cores/router/app_routes.dart';

void main() {
  test('chaque route du shell a son libellé dans le fil d\'Ariane', () {
    final expected = {
      AppRoutes.home: AppTexts.navDashboard,
      AppRoutes.products: AppTexts.navProducts,
      AppRoutes.sales: AppTexts.navSales,
      AppRoutes.clients: AppTexts.navClients,
      AppRoutes.transfers: AppTexts.navTransfers,
      AppRoutes.promotions: AppTexts.navPromotions,
      AppRoutes.credits: AppTexts.navCredits,
      AppRoutes.expenses: AppTexts.navExpenses,
      AppRoutes.closure: AppTexts.navClosure,
      AppRoutes.cashier: AppTexts.navCashierHistory,
      AppRoutes.users: AppTexts.navUsers,
      AppRoutes.logs: AppTexts.navLogs,
      AppRoutes.backup: AppTexts.navBackup,
      AppRoutes.serverConfig: AppTexts.navServer,
    };
    for (final MapEntry(key: route, value: label) in expected.entries) {
      expect(breadcrumbFor(route), [label], reason: route);
    }
  });

  test('mouvements d\'un produit (UUID) : Articles / Mouvements, section Articles active', () {
    const location = '/products/3f9c2a1b-0000-4000-8000-123456789abc/movements';

    expect(breadcrumbFor(location), [AppTexts.navProducts, AppTexts.movementTitle]);
    expect(destinationOf(location)?.route, AppRoutes.products);
  });

  test('route inconnue : pas de destination, fil d\'Ariane vide', () {
    expect(destinationOf('/inconnue'), isNull);
    expect(breadcrumbFor('/inconnue'), isEmpty);
  });

  test('un préfixe sans séparateur ne correspond pas (/salesx n\'est pas /sales)', () {
    expect(destinationOf('/salesx'), isNull);
  });

  test('destinations visibles : ordre de la barre latérale, administration masquée pour un caissier', () {
    final cashier = visibleDestinations(isAdmin: false).map((d) => d.route).toList();
    expect(cashier.take(3), [AppRoutes.home, AppRoutes.products, AppRoutes.sales]);
    expect(cashier, isNot(contains(AppRoutes.users)));
    expect(cashier.last, AppRoutes.serverConfig);

    expect(visibleDestinations(isAdmin: true).length, appDestinations.length);
  });

  test('chaque entrée a sa propre icône', () {
    final icons = appDestinations.map((d) => d.icon).toList();
    expect(icons.toSet().length, icons.length);
  });

  test('routes d\'administration : caisse, utilisateurs, journal, sauvegarde', () {
    expect(
      appDestinations.where((d) => d.adminOnly).map((d) => d.route).toSet(),
      {AppRoutes.cashier, AppRoutes.users, AppRoutes.logs, AppRoutes.backup},
    );
  });
}
