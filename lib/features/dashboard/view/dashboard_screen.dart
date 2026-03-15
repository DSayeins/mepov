import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/dashboard_stats.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/features/dashboard/view/bloc/dashboard_bloc.dart';
import 'package:mepov/features/dashboard/view/components/kpi_card.dart';
import 'package:mepov/features/dashboard/view/components/last_sale_section.dart';
import 'package:mepov/features/dashboard/view/components/overdue_credit_section.dart';
import 'package:mepov/features/dashboard/view/components/stock_alert_section.dart';

// ─────────────────────────────────────────────
//  DASHBOARD SCREEN
// ─────────────────────────────────────────────

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, this.user});

  final User? user;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with NotificationMixin<DashboardScreen> {
  bool get _isAdmin => widget.user?.isAdmin ?? false;
  @override
  void initState() {
    super.initState();
    context.read<DashboardBloc>().add(const DashboardInit());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DashboardBloc, DashboardState>(
      listener: (context, state) {
        if (state is DashboardError) showError(state.message);
      },
      child: BlocBuilder<DashboardBloc, DashboardState>(
        builder: (context, state) {
          final stats = state is DashboardLoaded ? state.stats : null;
          final isLoading = state is DashboardLoading;

          return ColoredBox(
            color: AppColors.bgBase,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(stats),
                  const AppGap(size: AppSpacing.xl),
                  _buildKpiGrid(stats, isLoading),
                  if (stats != null && stats.overdueCreditsCount > 0) ...[
                    const AppGap(size: AppSpacing.md),
                    OverdueCreditSection(credits: stats.overdueCredits),
                  ],
                  const AppGap(size: AppSpacing.xl),
                  Expanded(child: _buildBottomSection(stats, isLoading)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ───────────────────────────────────────────
  //  HEADER
  // ───────────────────────────────────────────

  Widget _buildHeader(DashboardStats? stats) {
    final now = DateTime.now();

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.accent, AppColors.gradientSecondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(color: AppColors.accent.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: const SizedBox(
                width: 60,
                height: 60,
                child: Center(child: Icon(FontAwesomeIcons.chartLine, color: Colors.white, size: 28)),
              ),
            ),
            const AppHGap(size: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${_getGreeting()},', style: AppTextStyles.body.copyWith(color: Colors.white70)),
                  const AppGap(size: AppSpacing.xs),
                  Text(AppTexts.dashboardTitle, style: AppTextStyles.h1.copyWith(color: Colors.white, fontSize: 28)),
                  const SizedBox(height: 4),
                  Text(_formatDate(now), style: AppTextStyles.body.copyWith(color: Colors.white70)),
                  if (stats != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Mis à jour à ${_formatTime(stats.lastUpdate)}',
                      style: AppTextStyles.bodySmall.copyWith(color: Colors.white60),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              onPressed: () => context.read<DashboardBloc>().add(const DashboardRefresh()),
              icon: const Icon(FontAwesomeIcons.arrowsRotate, color: Colors.white, size: 20),
              style: IconButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ───────────────────────────────────────────
  //  KPI SECTION
  // ───────────────────────────────────────────

  Widget _buildKpiGrid(DashboardStats? stats, bool isLoading) {
    if (isLoading) return _buildLoadingKpis();

    // Caissiers : indicateurs opérationnels uniquement (pas de CA)
    if (!_isAdmin) {
      return GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 4,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
        childAspectRatio: 1.8,
        children: [
          KpiCard(
            icon: FontAwesomeIcons.cartShopping,
            label: 'Ventes du jour',
            value: stats != null ? '${stats.totalSales}' : '0',
            color: AppColors.accent,
            trend: stats != null ? "aujourd'hui" : null,
          ),
          KpiCard(
            icon: FontAwesomeIcons.boxOpen,
            label: 'Ruptures de stock',
            value: stats != null ? '${stats.outOfStockCount}' : '0',
            color: stats != null && stats.outOfStockCount > 5 ? AppColors.danger : AppColors.textSecondary,
            trend: stats != null ? _getStockStatus(stats.outOfStockCount) : null,
          ),
          KpiCard(
            icon: FontAwesomeIcons.triangleExclamation,
            label: 'Stock faible',
            value: stats != null ? '${stats.nearThresholdCount}' : '0',
            color: AppColors.warning,
          ),
          KpiCard(
            icon: FontAwesomeIcons.creditCard,
            label: 'Crédits actifs',
            value: stats != null ? '${stats.activeCreditsCount}' : '0',
            color: AppColors.warning,
          ),
        ],
      );
    }

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 4,
      crossAxisSpacing: AppSpacing.md,
      mainAxisSpacing: AppSpacing.md,
      childAspectRatio: 1.8,
      children: [
        // ── Ligne 1 : indicateurs du jour ──
        KpiCard(
          icon: FontAwesomeIcons.sackDollar,
          label: 'CA du jour',
          value: stats != null ? Convert.intToCurrency(stats.dailyRevenue) : '0 FCFA',
          color: AppColors.success,
          trend: stats != null && stats.growthRate > 0 ? '+${stats.growthRate.toStringAsFixed(1)}%' : null,
        ),
        KpiCard(
          icon: FontAwesomeIcons.cartShopping,
          label: 'Ventes',
          value: stats != null ? '${stats.totalSales}' : '0',
          color: AppColors.accent,
          trend: stats != null ? "aujourd'hui" : null,
        ),
        KpiCard(
          icon: FontAwesomeIcons.wallet,
          label: 'Panier moyen',
          value: stats != null ? Convert.intToCurrency(stats.averageCartValue.toInt()) : '0 FCFA',
          color: AppColors.warning,
        ),
        KpiCard(
          icon: FontAwesomeIcons.boxOpen,
          label: 'Ruptures',
          value: stats != null ? '${stats.outOfStockCount}' : '0',
          color: stats != null && stats.outOfStockCount > 5 ? AppColors.danger : AppColors.textSecondary,
          trend: stats != null ? _getStockStatus(stats.outOfStockCount) : null,
        ),
        // ── Ligne 2 : vue élargie ──
        KpiCard(
          icon: FontAwesomeIcons.chartBar,
          label: 'CA semaine',
          value: stats != null ? Convert.intToCurrency(stats.weeklyRevenue) : '0 FCFA',
          color: AppColors.gradientSecondary,
        ),
        KpiCard(
          icon: FontAwesomeIcons.calendarDays,
          label: 'CA mois',
          value: stats != null ? Convert.intToCurrency(stats.monthlyRevenue) : '0 FCFA',
          color: AppColors.success,
        ),
        KpiCard(
          icon: FontAwesomeIcons.handHoldingDollar,
          label: 'Crédits restants',
          value: stats != null ? Convert.intToCurrency(stats.totalCreditRemaining) : '0 FCFA',
          color: AppColors.danger,
        ),
        KpiCard(
          icon: FontAwesomeIcons.creditCard,
          label: 'Crédits actifs',
          value: stats != null ? '${stats.activeCreditsCount}' : '0',
          color: AppColors.warning,
        ),
      ],
    );
  }

  Widget _buildLoadingKpis() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 4,
      crossAxisSpacing: AppSpacing.md,
      mainAxisSpacing: AppSpacing.md,
      childAspectRatio: 1.8,
      children: List.generate(
        8,
        (_) => DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.bgSurface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border),
          ),
          child: const Center(
            child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(AppColors.accent)),
          ),
        ),
      ),
    );
  }

  // ───────────────────────────────────────────
  //  BOTTOM SECTION
  // ───────────────────────────────────────────

  Widget _buildBottomSection(DashboardStats? stats, bool isLoading) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: StockAlertSection(
            outOfStock: stats?.outOfStockProducts ?? [],
            nearThreshold: stats?.nearThresholdProducts ?? [],
            isLoading: isLoading,
          ),
        ),
        const AppHGap(size: AppSpacing.xl),
        Expanded(
          child: LastSaleSection(sales: stats?.recentSales ?? [], isLoading: isLoading),
        ),
      ],
    );
  }

  // ───────────────────────────────────────────
  //  HELPERS
  // ───────────────────────────────────────────

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Bonjour';
    if (hour < 18) return 'Bon après-midi';
    return 'Bonsoir';
  }

  String _formatDate(DateTime date) {
    const months = [
      'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
      'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre',
    ];
    const days = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'];
    return '${days[date.weekday - 1]} ${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _getStockStatus(int count) {
    if (count < 3) return 'Bon';
    if (count < 10) return 'Moyen';
    return 'Critique';
  }
}
