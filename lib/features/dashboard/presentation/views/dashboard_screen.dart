import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/router/app_routes.dart';
import 'package:mepov/cores/enums/date_preset.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/dashboard_data.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_refresh_button.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/cores/widgets/app_stat_card.dart';
import 'package:mepov/features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:mepov/features/sale/presentation/bloc/sale_bloc.dart';
import 'package:mepov/features/sale/presentation/views/sale_detail_panel.dart';

// ─────────────────────────────────────────────
//  DASHBOARD SCREEN
// ─────────────────────────────────────────────

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<DashboardBloc>()..add(const LoadDashboardRequested()),
      child: const _DashboardView(),
    );
  }
}

// ─────────────────────────────────────────────
//  VIEW
// ─────────────────────────────────────────────

class _DashboardView extends StatefulWidget {
  const _DashboardView();

  @override
  State<_DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<_DashboardView> {
  // Derniers indicateurs chargés : restent affichés pendant un rafraîchissement.
  DashboardData? _last;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        if (state is DashboardLoaded) _last = state.data;
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: AppSpacing.xl),
              Expanded(child: _buildBody(context, state)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    final today = DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(DateTime.now());
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppTexts.dashboardTitle, style: AppTextStyles.h1),
            const SizedBox(height: AppSpacing.xs),
            Text(today, style: AppTextStyles.bodySm),
          ],
        ),
        const Spacer(),
        AppRefreshButton(onTap: () => context.read<DashboardBloc>().add(const LoadDashboardRequested())),
      ],
    );
  }

  Widget _buildBody(BuildContext context, DashboardState state) {
    final last = _last;
    if (state is DashboardLoading || state is DashboardInitial) {
      if (last == null) return const Center(child: CircularProgressIndicator(semanticsLabel: AppTexts.loading));
      // Rafraîchissement : les chiffres précédents restent affichés sous une barre de progression.
      return Column(
        children: [
          const SizedBox(height: 2, child: LinearProgressIndicator()),
          Expanded(child: _buildContent(context, last)),
        ],
      );
    }
    if (state is DashboardFailure) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(state.message, style: AppTextStyles.body),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: () => context.read<DashboardBloc>().add(const LoadDashboardRequested()),
              child: Text(AppTexts.retry),
            ),
          ],
        ),
      );
    }
    if (state is DashboardLoaded) {
      return _buildContent(context, state.data);
    }
    return const SizedBox.shrink();
  }

  Widget _buildContent(BuildContext context, DashboardData data) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatGrid(context, data),
          if (sl<UserService>().isAdmin) ...[
            const SizedBox(height: AppSpacing.xl),
            _MonthlyStatsChart(stats: data.stats, year: DateTime.now().year),
          ],
          const SizedBox(height: AppSpacing.xl),
          _buildLists(data),
        ],
      ),
    );
  }

  Widget _buildStatGrid(BuildContext context, DashboardData data) {
    // Flux du jour (montants réservés aux administrateurs), puis états actuels.
    final cards = [
      AppStatCard(
        label: AppTexts.dashboardSales,
        value: '${data.salesCount}',
        icon: Icons.receipt_long_outlined,
        color: AppColors.accent,
      ),
      if (sl<UserService>().isAdmin) ...[
        AppStatCard(
          label: AppTexts.dashboardCA,
          value: Convert.numberToDisplay(data.ca),
          icon: Icons.trending_up_rounded,
          color: AppColors.success,
        ),
        AppStatCard(
          label: AppTexts.dashboardEncaisse,
          value: Convert.numberToDisplay(data.totalEncaisse),
          icon: Icons.payments_outlined,
          color: AppColors.success,
        ),
      ],
      AppStatCard(
        label: AppTexts.dashboardClients,
        value: '${data.clientsCount}',
        icon: Icons.people_outline,
        color: AppColors.accent,
      ),
      AppStatCard(
        onTap: () => context.go(AppRoutes.credits),
        label: AppTexts.dashboardCredits,
        value: AppTexts.dashboardCreditsValue(data.creditsCount, Convert.numberToDisplay(data.creditsAmount)),
        icon: Icons.hourglass_empty_rounded,
        color: AppColors.warning,
      ),
      AppStatCard(
        onTap: () => context.go(AppRoutes.productsLowStock),
        label: AppTexts.dashboardLowStock,
        value: AppTexts.dashboardLowStockValue(data.lowStockCount),
        icon: Icons.warning_amber_rounded,
        color: AppColors.danger,
      ),
    ];
    // Rangées pleines : jusqu'à 4 cartes sur une rangée, au-delà deux rangées égales (6 → 3 + 3).
    final perRow = cards.length <= 4 ? cards.length : (cards.length / 2).ceil();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppTexts.dashboardStats, style: AppTextStyles.h2),
        const SizedBox(height: AppSpacing.lg),
        for (var start = 0; start < cards.length; start += perRow) ...[
          if (start > 0) const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              for (var i = start; i < start + perRow; i++) ...[
                if (i > start) const SizedBox(width: AppSpacing.md),
                // Dernière rangée incomplète : emplacement vide pour garder la largeur des cartes.
                Expanded(child: i < cards.length ? cards[i] : const SizedBox()),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildLists(DashboardData data) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _TopProductsPanel(products: data.topProducts)),
        const SizedBox(width: AppSpacing.xl),
        Expanded(child: _RecentSalesPanel(sales: data.recentSales)),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  TOP PRODUCTS PANEL
// ─────────────────────────────────────────────

class _TopProductsPanel extends StatelessWidget {
  const _TopProductsPanel({required this.products});

  final List<TopProduct> products;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: AppColors.shadowOverlay(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PanelHeader(
            title: AppTexts.dashboardBestSellersPeriod(DatePreset.thisMonth.label),
            icon: Icons.star_outline_rounded,
          ),
          const Divider(height: 1),
          if (products.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Center(child: Text(AppTexts.dashboardBestSellersEmpty, style: AppTextStyles.bodySm)),
            )
          else
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  for (int i = 0; i < products.length; i++) ...[
                    _TopProductCard(rank: i + 1, product: products[i]),
                    if (i < products.length - 1) const SizedBox(height: AppSpacing.sm),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _TopProductCard extends StatelessWidget {
  const _TopProductCard({required this.rank, required this.product});

  final int rank;
  final TopProduct product;

  @override
  Widget build(BuildContext context) {
    final (Color rankColor, Color rankBg, Color borderColor) = switch (rank) {
      1 => (AppColors.rankGold, AppColors.rankGoldSoft, AppColors.rankGoldBorder),
      2 => (AppColors.rankSilver, AppColors.rankSilverSoft, AppColors.rankSilverBorder),
      3 => (AppColors.rankBronze, AppColors.rankBronzeSoft, AppColors.rankBronzeBorder),
      _ => (AppColors.textMuted, AppColors.bgSurface, AppColors.border),
    };
    final isPodium = rank <= 3;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: isPodium ? borderColor.withValues(alpha: 0.4) : AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: rankBg,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: rankColor.withValues(alpha: 0.4)),
            ),
            child: Center(
              child: Text(
                '$rank',
                style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w700, color: rankColor),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(product.productName, style: AppTextStyles.bodyMedium, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.accentSoft,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Text(
              '${product.quantitySold}',
              style: AppTextStyles.amountXs.copyWith(color: AppColors.accent),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  RECENT SALES PANEL
// ─────────────────────────────────────────────

class _RecentSalesPanel extends StatelessWidget {
  const _RecentSalesPanel({required this.sales});

  final List<Sale> sales;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: AppColors.shadowOverlay(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PanelHeader(title: AppTexts.dashboardRecent, icon: Icons.access_time_rounded),
          const Divider(height: 1),
          if (sales.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Center(child: Text(AppTexts.noData, style: AppTextStyles.bodySm)),
            )
          else
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  for (int i = 0; i < sales.length; i++) ...[
                    // Détail réservé aux administrateurs, comme l'historique des ventes.
                    _RecentSaleCard(
                      sale: sales[i],
                      onTap: sl<UserService>().isAdmin ? () => _showSaleDetail(context, sales[i]) : null,
                    ),
                    if (i < sales.length - 1) const SizedBox(height: AppSpacing.sm),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Détail d'une vente (lignes, paiements, réimpression du ticket) dans une fenêtre.
void _showSaleDetail(BuildContext context, Sale sale) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog(
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: 460,
        height: 600,
        child: BlocProvider(
          create: (_) => sl<SaleBloc>(),
          child: BlocListener<SaleBloc, SaleState>(
            // Échec d'impression du ticket.
            listener: (context, state) {
              if (state is SaleFailure) context.showSnackBar(state.message, type: SnackBarType.error);
            },
            child: SaleDetailPanel(sale: sale, onClose: () => Navigator.of(dialogContext).pop()),
          ),
        ),
      ),
    ),
  );
}

class _RecentSaleCard extends StatefulWidget {
  const _RecentSaleCard({required this.sale, this.onTap});

  final Sale sale;

  /// Ouvre le détail ; ligne cliquable (souris, Tab puis Entrée ou Espace) si renseigné.
  final VoidCallback? onTap;

  @override
  State<_RecentSaleCard> createState() => _RecentSaleCardState();
}

class _RecentSaleCardState extends State<_RecentSaleCard> {
  bool _highlighted = false;

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap;
    final card = _buildCard();
    if (onTap == null) return Semantics(container: true, child: card);
    return Semantics(
      container: true,
      button: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (v) => setState(() => _highlighted = v),
        onShowFocusHighlight: (v) => setState(() => _highlighted = v),
        actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => onTap())},
        child: GestureDetector(onTap: onTap, child: card),
      ),
    );
  }

  Widget _buildCard() {
    final sale = widget.sale;
    final (Color color, Color bg, String label, IconData icon) = switch (sale.type) {
      SaleType.sale   => (AppColors.accent, AppColors.accentSoft, AppTexts.saleCaisse, Icons.receipt_long_outlined),
      SaleType.credit => (AppColors.warning, AppColors.warningSoft, AppTexts.saleCredit, Icons.hourglass_empty_rounded),
      SaleType.refund => (AppColors.danger, AppColors.dangerSoft, AppTexts.saleRefund, Icons.undo_rounded),
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: _highlighted ? AppColors.accent : AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(sale.createdAt),
                  style: AppTextStyles.bodySm,
                ),
                if (sale.client != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    sale.client!.name,
                    style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(Convert.numberToDisplay(sale.total), style: AppTextStyles.amountXs),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.sm)),
                child: Text(label, style: AppTextStyles.badge.copyWith(color: color)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  MONTHLY STATS CHART
// ─────────────────────────────────────────────

class _MonthlyStatsChart extends StatelessWidget {
  const _MonthlyStatsChart({required this.stats, required this.year});

  final Map<int, int> stats;

  /// Année des montants (celle de la requête : l'année en cours).
  final int year;

  String get _spokenStats {
    final months = [
      for (var month = 1; month <= 12; month++)
        if (stats[month] case final amount? when amount != 0)
          '${AppTexts.clockMonths[month - 1]} : ${Convert.numberToDisplay(amount)}',
    ];
    return months.isEmpty ? AppTexts.noData : months.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final currentMonth = DateTime.now().month;
    final maxVal = stats.values.fold<int>(0, (m, v) => v > m ? v : m);
    final maxY = maxVal > 0 ? maxVal * 1.2 : 100.0;

    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: AppColors.shadowOverlay(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PanelHeader(title: AppTexts.dashboardMonthlyRevenue(year), icon: Icons.bar_chart_rounded),
          const SizedBox(height: AppSpacing.md),
          // Lecteur d'écran : les montants par mois, à la place du dessin.
          Semantics(
            container: true,
            label: _spokenStats,
            excludeSemantics: true,
            child: SizedBox(
              height: 180,
              child: BarChart(
                BarChartData(
                  maxY: maxY,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) => FlLine(color: AppColors.border, strokeWidth: 1, dashArray: [4, 4]),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    // Axe des montants : quatre graduations, sans la valeur du haut (marge de 20 %).
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 72,
                        interval: maxY / 4,
                        getTitlesWidget: (value, meta) => value >= meta.max
                            ? const SizedBox.shrink()
                            : Text(Convert.numberToDisplay(value.toInt()), style: AppTextStyles.caption),
                      ),
                    ),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, _) {
                          final month = value.toInt() + 1;
                          return Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.xs),
                            child: Text(
                              AppTexts.clockMonths[value.toInt()],
                              style: AppTextStyles.badge.copyWith(
                                color: month == currentMonth ? AppColors.accent : AppColors.textMuted,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: List.generate(12, (i) {
                    final month = i + 1;
                    final value = stats[month] ?? 0;
                    final active = month == currentMonth;
                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: value.toDouble(),
                          width: 18,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                          color: active ? AppColors.accent : AppColors.accentSoft,
                        ),
                      ],
                    );
                  }),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => AppColors.bgElevated,
                      getTooltipItem: (group, _, rod, _) => BarTooltipItem(
                        Convert.numberToDisplay(rod.toY.toInt()),
                        AppTextStyles.amountXs,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  PANEL HEADER
// ─────────────────────────────────────────────

class _PanelHeader extends StatelessWidget {
  const _PanelHeader({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textMuted),
          const SizedBox(width: AppSpacing.sm),
          Text(title, style: AppTextStyles.h3),
        ],
      ),
    );
  }
}
