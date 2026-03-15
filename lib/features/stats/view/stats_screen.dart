import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/best_seller.dart';
import 'package:mepov/cores/models/expense_summary.dart';
import 'package:mepov/cores/models/stats_data.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/features/stats/view/bloc/stats_bloc.dart';

// ─────────────────────────────────────────────
//  STATS SCREEN — Statistiques professionnelles
// ─────────────────────────────────────────────

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> with NotificationMixin<StatsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<StatsBloc>().add(const StatsInit());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<StatsBloc, StatsState>(
      listener: (context, state) {
        if (state is StatsError) showError(state.message);
      },
      builder: (context, state) {
        final stats = state is StatsLoaded ? state.stats : null;
        final isLoading = state is StatsLoading;
        final period = stats?.period ?? StatsPeriod.month;

        return BaseScreenLayout(
          header: ScreenHeader(
            title: 'Statistiques',
            icon: FontAwesomeIcons.chartPie,
            subtitle: Text(_periodLabel(period), style: AppTextStyles.bodySmall),
            actions: [
              _PeriodSelector(
                current: period,
                onChanged: (p) => context.read<StatsBloc>().add(StatsChangePeriod(p)),
              ),
              const SizedBox(width: AppSpacing.sm),
              _RefreshButton(onTap: () => context.read<StatsBloc>().add(const StatsRefresh())),
            ],
          ),
          body: isLoading
              ? const LoadingContent()
              : stats == null
              ? const EmptyContent(icon: FontAwesomeIcons.chartPie, title: 'Aucune donnée disponible')
              : _StatsContent(stats: stats),
        );
      },
    );
  }

  String _periodLabel(StatsPeriod period) => switch (period) {
    StatsPeriod.day => "Aujourd'hui",
    StatsPeriod.week => 'Cette semaine',
    StatsPeriod.month => 'Ce mois',
    StatsPeriod.year => 'Cette année',
  };
}

// ─────────────────────────────────────────────
//  CONTENU PRINCIPAL
// ─────────────────────────────────────────────

class _StatsContent extends StatelessWidget {
  const _StatsContent({required this.stats});
  final StatsData stats;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _KpiRow(stats: stats),
          const SizedBox(height: AppSpacing.xl),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _BestSellersPanel(items: stats.bestSellers)),
              const SizedBox(width: AppSpacing.xl),
              Expanded(
                child: _ExpensePanel(
                  items: stats.expenseSummary,
                  total: stats.totalExpenses,
                  creditPending: stats.creditPending,
                  activeCreditsCount: stats.activeCreditsCount,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          _TrendPanel(trend: stats.trend, period: stats.period),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  KPI ROW — 4 indicateurs clés
// ─────────────────────────────────────────────

class _KpiRow extends StatelessWidget {
  const _KpiRow({required this.stats});
  final StatsData stats;

  @override
  Widget build(BuildContext context) {
    final profitColor = stats.isProfitable ? AppColors.success : AppColors.danger;
    final marginColor = stats.profitMargin >= 20
        ? AppColors.success
        : stats.profitMargin >= 10
        ? AppColors.warning
        : AppColors.danger;

    return Row(
      children: [
        Expanded(
          child: _KpiCard(
            label: "Chiffre d'affaires",
            value: Convert.intToCurrency(stats.totalRevenue),
            icon: FontAwesomeIcons.sackDollar,
            color: AppColors.success,
            sub: '${stats.salesCount} ventes · moy. ${Convert.intToCurrency(stats.averageCart)}',
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _KpiCard(
            label: 'Dépenses',
            value: Convert.intToCurrency(stats.totalExpenses),
            icon: FontAwesomeIcons.fileInvoiceDollar,
            color: AppColors.danger,
            sub: '${stats.expenseSummary.length} catégorie${stats.expenseSummary.length > 1 ? 's' : ''}',
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _KpiCard(
            label: 'Profit net',
            value: Convert.intToCurrency(stats.netProfit.abs()),
            icon: FontAwesomeIcons.scaleBalanced,
            color: profitColor,
            sub: stats.isProfitable ? 'Bénéfice' : 'Déficit',
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _KpiCard(
            label: 'Marge nette',
            value: '${stats.profitMargin.toStringAsFixed(1)}%',
            icon: FontAwesomeIcons.percent,
            color: marginColor,
            sub: 'Crédits actifs : ${stats.activeCreditsCount}',
          ),
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.sub,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: SizedBox(
                width: 36,
                height: 36,
                child: Icon(icon, size: 16, color: color),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(value, style: AppTextStyles.amountLarge.copyWith(color: color, fontSize: 20)),
            const SizedBox(height: 2),
            Text(label, style: AppTextStyles.bodyStrong.copyWith(fontSize: 13)),
            if (sub != null) ...[
              const SizedBox(height: 2),
              Text(sub!, style: AppTextStyles.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  BEST SELLERS PANEL
// ─────────────────────────────────────────────

class _BestSellersPanel extends StatelessWidget {
  const _BestSellersPanel({required this.items});
  final List<BestSeller> items;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      icon: FontAwesomeIcons.trophy,
      title: 'Top articles',
      child: items.isEmpty
          ? const _EmptyPanel(message: 'Aucune vente sur cette période')
          : Column(
              children: [
                for (final (i, item) in items.take(8).indexed) _BestSellerRow(rank: i + 1, item: item),
              ],
            ),
    );
  }
}

class _BestSellerRow extends StatelessWidget {
  const _BestSellerRow({required this.rank, required this.item});
  final int rank;
  final BestSeller item;

  @override
  Widget build(BuildContext context) {
    final rankColor = switch (rank) {
      1 => AppColors.warning,
      2 => AppColors.textSecondary,
      3 => AppColors.warning,
      _ => AppColors.textMuted,
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 22,
            child: Text(
              '$rank',
              style: AppTextStyles.bodyStrong.copyWith(color: rankColor, fontSize: 13),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(item.name, style: AppTextStyles.bodyStrong.copyWith(fontSize: 13)),
                if (item.description.isNotEmpty)
                  Text(
                    item.description,
                    style: AppTextStyles.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.accentSoft,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              child: Text(
                '${item.quantity}',
                style: AppTextStyles.badge.copyWith(color: AppColors.accent),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  EXPENSE PANEL
// ─────────────────────────────────────────────

class _ExpensePanel extends StatelessWidget {
  const _ExpensePanel({
    required this.items,
    required this.total,
    required this.creditPending,
    required this.activeCreditsCount,
  });

  final List<ExpenseSummary> items;
  final int total;
  final int creditPending;
  final int activeCreditsCount;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      icon: FontAwesomeIcons.chartPie,
      title: 'Répartition des dépenses',
      trailing: activeCreditsCount > 0
          ? Text(
              'Crédits : ${Convert.intToCurrency(creditPending)}',
              style: AppTextStyles.badge.copyWith(color: AppColors.warning),
            )
          : null,
      child: items.isEmpty
          ? const _EmptyPanel(message: 'Aucune dépense sur cette période')
          : Column(
              children: [
                for (final item in items.take(8)) _ExpenseRow(item: item, total: total),
              ],
            ),
    );
  }
}

class _ExpenseRow extends StatelessWidget {
  const _ExpenseRow({required this.item, required this.total});
  final ExpenseSummary item;
  final int total;

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? item.amount / total : 0.0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(item.description, style: AppTextStyles.bodyStrong.copyWith(fontSize: 13)),
              ),
              Text(Convert.intToCurrency(item.amount), style: AppTextStyles.amountSmall),
              const SizedBox(width: 8),
              SizedBox(
                width: 36,
                child: Text(
                  '${(pct * 100).toStringAsFixed(0)}%',
                  textAlign: TextAlign.right,
                  style: AppTextStyles.badge.copyWith(color: AppColors.warning),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              backgroundColor: AppColors.bgElevated,
              color: AppColors.warning,
              minHeight: 4,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  TREND PANEL — Graphique de tendance (barres)
// ─────────────────────────────────────────────

class _TrendPanel extends StatelessWidget {
  const _TrendPanel({required this.trend, required this.period});
  final List<DailyStat> trend;
  final StatsPeriod period;

  @override
  Widget build(BuildContext context) {
    if (trend.isEmpty) return const SizedBox.shrink();
    final allZero = trend.every((d) => d.revenue == 0);
    if (allZero) return const SizedBox.shrink();

    final maxRevenue = trend.map((d) => d.revenue).reduce((a, b) => a > b ? a : b);
    final title = switch (period) {
      StatsPeriod.day => 'Ventes par tranche horaire',
      StatsPeriod.week => 'Ventes des 7 derniers jours',
      StatsPeriod.month => 'Ventes par semaine',
      StatsPeriod.year => 'Ventes par mois',
    };

    return _Panel(
      icon: FontAwesomeIcons.chartBar,
      title: title,
      child: Column(
        children: [
          for (final stat in trend)
            _TrendBar(stat: stat, maxRevenue: maxRevenue),
        ],
      ),
    );
  }
}

class _TrendBar extends StatelessWidget {
  const _TrendBar({required this.stat, required this.maxRevenue});
  final DailyStat stat;
  final int maxRevenue;

  @override
  Widget build(BuildContext context) {
    final fraction = maxRevenue > 0 ? (stat.revenue / maxRevenue).clamp(0.0, 1.0) : 0.0;
    final isMax = maxRevenue > 0 && stat.revenue == maxRevenue;
    final barColor = isMax ? AppColors.success : AppColors.accent;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: Text(
              stat.label,
              style: AppTextStyles.bodySmall.copyWith(
                color: isMax ? AppColors.textPrimary : AppColors.textSecondary,
                fontWeight: isMax ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Stack(
              children: [
                Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.bgElevated,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: fraction,
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 140,
            child: Text(
              Convert.intToCurrency(stat.revenue),
              textAlign: TextAlign.right,
              style: AppTextStyles.amountSmall.copyWith(
                color: isMax ? AppColors.success : AppColors.textSecondary,
                fontWeight: isMax ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 4),
          SizedBox(
            width: 32,
            child: Text(
              stat.count > 0 ? '×${stat.count}' : '',
              style: AppTextStyles.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  SHARED WIDGETS
// ─────────────────────────────────────────────

class _Panel extends StatelessWidget {
  const _Panel({required this.icon, required this.title, required this.child, this.trailing});

  final IconData icon;
  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(icon, size: 14, color: AppColors.accent),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(title, style: AppTextStyles.bodyStrong)),
                if (trailing case final t?) t,
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(color: AppColors.border, height: 1),
            const SizedBox(height: AppSpacing.md),
            child,
          ],
        ),
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Center(
        child: Text(message, style: AppTextStyles.body.copyWith(color: AppColors.textMuted)),
      ),
    );
  }
}

class _PeriodSelector extends StatelessWidget {
  const _PeriodSelector({required this.current, required this.onChanged});
  final StatsPeriod current;
  final ValueChanged<StatsPeriod> onChanged;

  static const _periods = [
    (StatsPeriod.day, 'Jour'),
    (StatsPeriod.week, 'Semaine'),
    (StatsPeriod.month, 'Mois'),
    (StatsPeriod.year, 'Année'),
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: _periods.map((p) {
          final isSelected = p.$1 == current;
          return MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => onChanged(p.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  p.$2,
                  style: AppTextStyles.bodyStrong.copyWith(
                    fontSize: 12,
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _RefreshButton extends StatefulWidget {
  const _RefreshButton({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_RefreshButton> createState() => _RefreshButtonState();
}

class _RefreshButtonState extends State<_RefreshButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 130),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _hovered ? AppColors.bgHover : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: _hovered ? AppColors.borderStrong : AppColors.border),
          ),
          child: const Icon(FontAwesomeIcons.arrowsRotate, size: 13, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}
