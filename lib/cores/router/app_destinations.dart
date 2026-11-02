import 'package:flutter/material.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/router/app_routes.dart';

/// Groupe de la barre latérale. [footer] : bas de la barre, sans titre (au-dessus de la déconnexion).
enum NavSection {
  main(AppTexts.navSectionPrincipal),
  finances(AppTexts.navSectionFinances),
  admin(AppTexts.navSectionAdmin),
  footer(null);

  const NavSection(this.title);

  final String? title;
}

/// Écran du shell : seule description de la navigation, lue par la barre latérale, le fil d'Ariane et
/// le routeur (routes d'administration). Une section ajoutée ici apparaît partout.
class AppDestination {
  const AppDestination({
    required this.route,
    required this.label,
    required this.icon,
    required this.section,
    this.adminOnly = false,
    this.children = const {},
  });

  final String route;
  final String label;
  final IconData icon;
  final NavSection section;
  final bool adminOnly;

  /// Sous-écrans (motif du chemin complet → libellé ajouté au fil d'Ariane).
  final Map<String, String> children;
}

/// Ordre d'affichage dans la barre latérale.
const appDestinations = [
  AppDestination(
    route: AppRoutes.home,
    label: AppTexts.navDashboard,
    icon: Icons.dashboard_outlined,
    section: NavSection.main,
  ),
  AppDestination(
    route: AppRoutes.products,
    label: AppTexts.navProducts,
    icon: Icons.inventory_2_outlined,
    section: NavSection.main,
    children: {r'^/products/[^/]+/movements$': AppTexts.movementTitle},
  ),
  AppDestination(
    route: AppRoutes.sales,
    label: AppTexts.navSales,
    icon: Icons.point_of_sale_outlined,
    section: NavSection.main,
  ),
  AppDestination(
    route: AppRoutes.clients,
    label: AppTexts.navClients,
    icon: Icons.people_outline_rounded,
    section: NavSection.main,
  ),
  AppDestination(
    route: AppRoutes.transfers,
    label: AppTexts.navTransfers,
    icon: Icons.swap_horiz_rounded,
    section: NavSection.main,
  ),
  AppDestination(
    route: AppRoutes.promotions,
    label: AppTexts.navPromotions,
    icon: Icons.local_offer_outlined,
    section: NavSection.finances,
  ),
  AppDestination(
    route: AppRoutes.credits,
    label: AppTexts.navCredits,
    icon: Icons.credit_card_outlined,
    section: NavSection.finances,
  ),
  AppDestination(
    route: AppRoutes.expenses,
    label: AppTexts.navExpenses,
    icon: Icons.receipt_long_outlined,
    section: NavSection.finances,
  ),
  AppDestination(
    route: AppRoutes.closure,
    label: AppTexts.navClosure,
    icon: Icons.lock_clock_outlined,
    section: NavSection.finances,
  ),
  AppDestination(
    route: AppRoutes.cashier,
    label: AppTexts.navCashierHistory,
    icon: Icons.account_balance_wallet_outlined,
    section: NavSection.finances,
    adminOnly: true,
  ),
  AppDestination(
    route: AppRoutes.users,
    label: AppTexts.navUsers,
    icon: Icons.manage_accounts_outlined,
    section: NavSection.admin,
    adminOnly: true,
  ),
  AppDestination(
    route: AppRoutes.logs,
    label: AppTexts.navLogs,
    icon: Icons.history_rounded,
    section: NavSection.admin,
    adminOnly: true,
  ),
  AppDestination(
    route: AppRoutes.backup,
    label: AppTexts.navBackup,
    icon: Icons.backup_outlined,
    section: NavSection.admin,
    adminOnly: true,
  ),
  AppDestination(
    route: AppRoutes.serverConfig,
    label: AppTexts.navServer,
    icon: Icons.dns_outlined,
    section: NavSection.footer,
  ),
];

/// Destinations affichées pour ce rôle, dans l'ordre de la barre latérale (raccourcis Ctrl+1 à Ctrl+9).
List<AppDestination> visibleDestinations({required bool isAdmin}) => [
  for (final section in NavSection.values)
    for (final d in appDestinations)
      if (d.section == section && (!d.adminOnly || isAdmin)) d,
];

/// Destination d'un chemin : la route elle-même ou l'un de ses sous-écrans (`/products/…`).
AppDestination? destinationOf(String location) {
  for (final d in appDestinations) {
    if (location == d.route || location.startsWith('${d.route}/')) return d;
  }
  return null;
}

/// Fil d'Ariane (sans le nom de l'application) : libellé de la destination, puis du sous-écran.
List<String> breadcrumbFor(String location) {
  final d = destinationOf(location);
  if (d == null) return const [];
  if (location == d.route) return [d.label];
  for (final MapEntry(key: pattern, value: label) in d.children.entries) {
    if (RegExp(pattern).hasMatch(location)) return [d.label, label];
  }
  return [d.label];
}
