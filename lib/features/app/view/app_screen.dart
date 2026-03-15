import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/components/not_authorized.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/features/app/view/bloc/app_bloc.dart';
import 'package:mepov/features/auth/view/bloc/auth_bloc.dart';
import 'package:mepov/features/cashier/view/bloc/cashier_bloc.dart';
import 'package:mepov/features/credit/view/bloc/credit_bloc.dart';
import 'package:mepov/features/cashier/view/cashier_screen.dart';
import 'package:mepov/features/cashier/view/components/cashier_opening_dialog.dart';
import 'package:mepov/features/credit/view/credit_screen.dart';
import 'package:mepov/features/dashboard/view/bloc/dashboard_bloc.dart';
import 'package:mepov/features/dashboard/view/dashboard_screen.dart';
import 'package:mepov/features/expense/view/expense_screen.dart';
import 'package:mepov/features/products/view/product_screen.dart';
import 'package:mepov/features/customer/view/customer_screen.dart';
import 'package:mepov/features/refund/view/refund_screen.dart';
import 'package:mepov/features/sale/home/view/sale_screen.dart';
import 'package:mepov/features/stats/view/bloc/stats_bloc.dart';
import 'package:mepov/features/stats/view/stats_screen.dart';
import 'package:mepov/features/backup/view/backup_dialog.dart';
import 'package:mepov/features/backup/view/bloc/backup_bloc.dart';
import 'package:mepov/features/purchase_order/view/bloc/purchase_order_bloc.dart';
import 'package:mepov/features/purchase_order/view/purchase_order_screen.dart';
import 'package:mepov/features/supplier/view/bloc/supplier_bloc.dart';
import 'package:mepov/features/supplier/view/supplier_screen.dart';
import 'package:mepov/features/user/views/user_screen.dart';
import 'package:mepov/features/user/views/bloc/user_bloc.dart';

// ─────────────────────────────────────────────
//  MODÈLE DE DESTINATION
// ─────────────────────────────────────────────

class _NavDestination {
  const _NavDestination({
    required this.icon,
    required this.label,
    required this.section,
    this.adminOnly = false,
    this.isLogout = false,
    this.isBackup = false,
    this.badgeCount,
  });

  final IconData icon;
  final String label;
  final String section;
  final bool adminOnly;
  final bool isLogout;
  final bool isBackup;
  final int? badgeCount;
}

// ─────────────────────────────────────────────
//  APP SCREEN
// ─────────────────────────────────────────────

class AppScreen extends StatefulWidget {
  const AppScreen({super.key, required this.user});
  final User user;

  @override
  State<AppScreen> createState() => _AppScreenState();
}

class _AppScreenState extends State<AppScreen> {
  int _index = 0;
  int _overdueCreditsCount = 0;

  User get _user => widget.user;
  bool get _isAdmin => _user.isAdmin; // ✅ helper, pas role.label == 'admin'

  // ── Destinations ────────────────────────────
  static const _destinations = [
    _NavDestination(icon: Icons.dashboard_outlined, label: 'Tableau de bord', section: 'Principal'),
    _NavDestination(icon: FontAwesomeIcons.boxesPacking, label: 'Articles', section: 'Principal'),
    _NavDestination(icon: FontAwesomeIcons.shop, label: 'Vente', section: 'Principal'),
    _NavDestination(icon: FontAwesomeIcons.creditCard, label: 'Crédit', section: 'Principal'),
    _NavDestination(icon: FontAwesomeIcons.rotateLeft, label: 'Remboursements', section: 'Principal'),
    _NavDestination(icon: FontAwesomeIcons.users, label: 'Clients', section: 'Principal'),
    _NavDestination(icon: Icons.money_outlined, label: 'Dépense', section: 'Finances'),
    _NavDestination(
      icon: FontAwesomeIcons.clockRotateLeft,
      label: 'Historique de caisse',
      section: 'Finances',
      adminOnly: true,
    ),
    _NavDestination(icon: FontAwesomeIcons.chartPie, label: 'Statistiques', section: 'Finances', adminOnly: true),
    _NavDestination(icon: FontAwesomeIcons.truck, label: 'Fournisseurs', section: 'Stocks', adminOnly: true),
    _NavDestination(icon: FontAwesomeIcons.fileLines, label: 'Approvisionnements', section: 'Stocks', adminOnly: true),
    _NavDestination(icon: FontAwesomeIcons.person, label: 'Utilisateurs', section: 'Admin', adminOnly: true),
    _NavDestination(icon: FontAwesomeIcons.database, label: 'Sauvegarde', section: 'Admin', adminOnly: true, isBackup: true),
    _NavDestination(icon: Icons.logout, label: 'Déconnexion', section: 'Session', isLogout: true),
  ];

  // ── Pages ────────────────────────────────────
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    context.read<AppBloc>().add(AppInit());

    _pages = [
      DashboardScreen(user: _user),
      ProductScreen(user: _user),
      const SaleScreen(),
      const CreditScreen(),
      const RefundScreen(),
      const CustomerScreen(),
      ExpenseScreen(user: _user),
      _guard(CashierScreen()),
      _guard(const StatsScreen()),
      _guard(const SupplierScreen()),
      _guard(const PurchaseOrderScreen()),
      _guard(UserScreen()),
      const SizedBox.shrink(), // backup — jamais affiché (ouvre un dialog)
      const SizedBox.shrink(), // logout — jamais affiché
    ];
  }

  Widget _guard(Widget page) => _isAdmin ? page : const NotAuthorized();

  // ── Sélection ────────────────────────────────
  void _onSelect(int i) {
    final dest = _destinations[i];

    if (dest.isLogout) {
      showDialog(
        context: context,
        builder: (_) => _LogoutDialog(onConfirm: () => context.read<AuthBloc>().add(AuthLogout(_user.id))),
      );
      return;
    }

    if (dest.isBackup) {
      showDialog(
        context: context,
        builder: (_) => BlocProvider.value(
          value: context.read<BackupBloc>(),
          child: const BackupDialog(),
        ),
      );
      return;
    }

    if (dest.adminOnly && !_isAdmin) return;

    setState(() => _index = i);
    if (i == 0) context.read<DashboardBloc>().add(DashboardInit());
    if (i == 3) context.read<CreditBloc>().add(const CreditInit());
    if (i == 7) context.read<CashierBloc>().add(CashierInit());
    if (i == 8) context.read<StatsBloc>().add(const StatsInit());
    if (i == 9) context.read<SupplierBloc>().add(const SupplierInit());
    if (i == 10) context.read<PurchaseOrderBloc>().add(const PurchaseOrderInit());
    if (i == 11) context.read<UserBloc>().add(UserInit());
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<DashboardBloc, DashboardState>(
          listener: (context, state) {
            if (state is DashboardLoaded) {
              setState(() => _overdueCreditsCount = state.stats.overdueCreditsCount);
            }
          },
        ),
        BlocListener<AppBloc, AppState>(
          listener: (context, state) {
            if (state is AppSuccess) {
              context.read<DashboardBloc>().add(DashboardInit());
              // Déclenche la sauvegarde automatique si nécessaire
              context.read<BackupBloc>().add(const BackupAutoCheck());
            }
            if (state is AppNeedsOpeningBalance) {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => BlocProvider.value(
                  value: context.read<CashierBloc>(),
                  child: CashierOpeningDialog(
                    cashier: state.cashier,
                    onConfirmed: () {
                      Navigator.pop(context);
                      context.read<AppBloc>().add(const AppSetReady());
                    },
                  ),
                ),
              );
            }
          },
        ),
      ],
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Sidebar(
            destinations: _destinations,
            selectedIndex: _index,
            isAdmin: _isAdmin,
            user: _user,
            onSelect: _onSelect,
            overdueCreditsCount: _overdueCreditsCount,
          ),
          Expanded(
            flex: 4,
            child: ColoredBox(
              color: AppColors.bgBase,
              child: IndexedStack(index: _index, children: _pages),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  LOGOUT DIALOG  (pattern inliné, sans QuestionDialog)
// ─────────────────────────────────────────────

class _LogoutDialog extends StatelessWidget {
  const _LogoutDialog({required this.onConfirm});
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.border),
      ),
      title: Row(
        children: [
          const Icon(Icons.logout, color: AppColors.danger, size: 20),
          const SizedBox(width: 10),
          Text('Déconnexion', style: AppTextStyles.bodyStrong.copyWith(fontSize: 15)),
        ],
      ),
      content: Text('Voulez-vous vraiment vous déconnecter ?', style: AppTextStyles.body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Annuler', style: AppTextStyles.body.copyWith(color: AppColors.textSecondary)),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(context);
            onConfirm();
          },
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          child: const Text('Déconnecter'),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  SIDEBAR
// ─────────────────────────────────────────────

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.destinations,
    required this.selectedIndex,
    required this.isAdmin,
    required this.user,
    required this.onSelect,
    this.overdueCreditsCount = 0,
  });

  final List<_NavDestination> destinations;
  final int selectedIndex;
  final bool isAdmin;
  final User user;
  final ValueChanged<int> onSelect;
  final int overdueCreditsCount;

  @override
  Widget build(BuildContext context) {
    // Groupement par section, conserve l'ordre d'insertion
    final sections = <String, List<(int, _NavDestination)>>{};
    for (var i = 0; i < destinations.length; i++) {
      sections.putIfAbsent(destinations[i].section, () => []).add((i, destinations[i]));
    }

    return SizedBox(
      width: 220,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.bgSurface,
          border: Border(right: BorderSide(color: AppColors.border)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Logo(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                children: [
                  for (final entry in sections.entries) ...[
                    if (entry.key != 'Session') _SectionLabel(entry.key),
                    for (final (i, dest) in entry.value)
                      _NavItem(
                        destination: dest,
                        isSelected: selectedIndex == i,
                        isLocked: dest.adminOnly && !isAdmin,
                        onTap: () => onSelect(i),
                        badgeOverride: dest.label == 'Crédit' && overdueCreditsCount > 0
                            ? overdueCreditsCount
                            : null,
                      ),
                    if (entry.key != 'Session') ...[
                      const SizedBox(height: 6),
                      const Divider(color: AppColors.border, height: 1, indent: 10, endIndent: 10),
                      const SizedBox(height: 6),
                    ],
                  ],
                ],
              ),
            ),
            _UserTile(user: user, isAdmin: isAdmin),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  LOGO
// ─────────────────────────────────────────────

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                boxShadow: [BoxShadow(color: AppColors.accentGlow, blurRadius: 14, offset: const Offset(0, 4))],
              ),
              child: SizedBox(
                width: 34,
                height: 34,
                child: Center(
                  // ✅ AppTextStyles au lieu de TextStyle inline
                  child: Text('M', style: AppTextStyles.bodyStrong.copyWith(color: Colors.white, fontSize: 15)),
                ),
              ),
            ),
            const SizedBox(width: 11),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mepov', style: AppTextStyles.bodyStrong.copyWith(fontSize: 15, letterSpacing: -0.3)),
                const SizedBox(height: 1),
                Text('Point de vente', style: AppTextStyles.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  USER TILE
// ─────────────────────────────────────────────

class _UserTile extends StatelessWidget {
  const _UserTile({required this.user, required this.isAdmin});
  final User user;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    final initials = user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U';
    final role = isAdmin ? 'Administrateur' : 'Caissier';

    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.accentSoft,
                shape: BoxShape.circle,
                // ✅ withValues au lieu de withOpacity
                border: Border.all(color: AppColors.accent.withValues(alpha: 0.3), width: 1.5),
              ),
              child: SizedBox(
                width: 32,
                height: 32,
                child: Center(
                  child: Text(
                    initials,
                    style: AppTextStyles.bodyStrong.copyWith(color: AppColors.accent, fontSize: 12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyStrong.copyWith(fontSize: 12),
                  ),
                  const SizedBox(height: 1),
                  Text(role, style: AppTextStyles.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(FontAwesomeIcons.rightFromBracket, size: 13, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  SECTION LABEL
// ─────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
      child: Text(label.toUpperCase(), style: AppTextStyles.label),
    );
  }
}

// ─────────────────────────────────────────────
//  NAV ITEM
// ─────────────────────────────────────────────

class _NavItem extends StatefulWidget {
  const _NavItem({
    required this.destination,
    required this.isSelected,
    required this.onTap,
    this.isLocked = false,
    this.badgeOverride,
  });

  final _NavDestination destination;
  final bool isSelected;
  final bool isLocked;
  final VoidCallback onTap;
  final int? badgeOverride;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isSelected = widget.isSelected;
    final isLogout = widget.destination.isLogout;
    final isLocked = widget.isLocked;

    // ── Couleurs selon état ──────────────────────
    final fgColor = isLocked
        ? AppColors.textMuted
        : isLogout
        ? AppColors.danger
        : isSelected
        ? AppColors.accent
        : _hovered
        ? AppColors.textPrimary
        : AppColors.textSecondary;

    final bgColor = isLocked
        ? Colors.transparent
        : isLogout
        ? (isSelected || _hovered ? AppColors.dangerSoft : Colors.transparent)
        : isSelected
        ? AppColors.accentSoft
        : _hovered
        ? AppColors.bgHover
        : Colors.transparent;

    // ✅ withValues au lieu de withOpacity
    final borderColor = isLocked
        ? Colors.transparent
        : isLogout
        ? (isSelected || _hovered ? AppColors.danger.withValues(alpha: 0.3) : Colors.transparent)
        : isSelected
        ? AppColors.accent.withValues(alpha: 0.3)
        : Colors.transparent;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: isLocked ? SystemMouseCursors.forbidden : SystemMouseCursors.click,
      child: GestureDetector(
        onTap: isLocked ? null : widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 130),
          margin: const EdgeInsets.symmetric(vertical: 1),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              // ✅ AnimatedOpacity au lieu d'AnimatedContainer sur height
              //    → évite le saut visuel qui décale l'icône
              AnimatedOpacity(
                duration: const Duration(milliseconds: 180),
                opacity: isSelected && !isLocked ? 1.0 : 0.0,
                child: Container(
                  width: 3,
                  height: 16,
                  margin: const EdgeInsets.only(right: 9),
                  decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(4)),
                ),
              ),

              Icon(widget.destination.icon, size: 14, color: fgColor),
              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  widget.destination.label,
                  style: AppTextStyles.bodyStrong.copyWith(
                    fontSize: 13,
                    fontWeight: isSelected && !isLocked ? FontWeight.w600 : FontWeight.w500,
                    color: fgColor,
                  ),
                ),
              ),

              if (isLocked) const Icon(FontAwesomeIcons.lock, size: 11, color: AppColors.textMuted),

              // ✅ DecoratedBox + Padding au lieu de Container
              if (!isLocked && (widget.badgeOverride ?? widget.destination.badgeCount) != null)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.danger,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Text(
                      '${widget.badgeOverride ?? widget.destination.badgeCount}',
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
