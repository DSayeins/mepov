import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/features/cashier/view/bloc/cashier_bloc.dart';
import 'package:mepov/features/cashier/view/components/cashier_detail_dialogs.dart';
import 'package:mepov/features/cashier/view/components/cashier_export_menu.dart';
import 'package:mepov/features/cashier/view/components/cashier_filter_form.dart';
import 'package:mepov/features/cashier/view/components/cashier_list_view.dart';
import 'package:mepov/features/cashier/view/components/cashier_closing_dialog.dart';
import 'package:mepov/features/cashier/view/components/cashier_stats_banner.dart';

// ─────────────────────────────────────────────
//  CASHIER SCREEN
// ─────────────────────────────────────────────

class CashierScreen extends StatefulWidget {
  const CashierScreen({super.key});

  @override
  State<CashierScreen> createState() => _CashierScreenState();
}

class _CashierScreenState extends State<CashierScreen> with NotificationMixin<CashierScreen> {
  bool _showFilters = false;
  bool _isExporting = false;

  // Conserve la dernière liste chargée (évite le flash pendant export/détails)
  List<Cashier> _lastCashiers = [];

  // Période du filtre actif (null = toutes les données)
  DateTime? _filterStart;
  DateTime? _filterEnd;

  // Caisse sélectionnée pour le drill-down + type de détail en cours de chargement
  Cashier? _selectedCashier;
  String? _loadingDetailType; // 'expenses' | 'payments' | 'refunds' | null

  @override
  void initState() {
    super.initState();
    context.read<CashierBloc>().add(CashierInit());
  }

  void _closeCashier() {
    final active = _lastCashiers.where((c) => !c.isClosed).lastOrNull;
    if (active == null) {
      showError('Aucune caisse ouverte à clôturer.');
      return;
    }
    showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<CashierBloc>(),
        child: CashierClosingDialog(cashier: active),
      ),
    );
  }

  void _viewExpenses(Cashier cashier) {
    _selectedCashier = cashier;
    context.read<CashierBloc>().add(CashierGetExpense(cashier.id));
  }

  void _viewPayments(Cashier cashier) {
    _selectedCashier = cashier;
    context.read<CashierBloc>().add(CashierGetPayments(cashier.id));
  }

  void _viewRefunds(Cashier cashier) {
    _selectedCashier = cashier;
    context.read<CashierBloc>().add(CashierGetRefunds(cashier.id));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CashierBloc, CashierState>(
      // Rebuild uniquement sur les états principaux
      buildWhen: (_, current) =>
          current is CashierInitial ||
          current is CashierLoading ||
          current is CashierDataLoaded ||
          current is CashierError,
      listener: (context, state) {
        // ── Données chargées ─────────────────
        if (state is CashierDataLoaded) {
          _lastCashiers = state.cashiers;
          _filterStart = state.start;
          _filterEnd = state.end;
        }

        // ── Export ───────────────────────────
        if (state is CashierExporting) setState(() => _isExporting = true);
        if (state is CashierExportSuccess) {
          setState(() => _isExporting = false);
          showSuccess(AppTexts.cashierExportSuccess);
        }

        // ── Erreurs ──────────────────────────
        if (state is CashierError) {
          setState(() {
            _isExporting = false;
            _loadingDetailType = null;
          });
          showError(state.message);
        }

        // ── Loading détails ──────────────────
        if (state is CashierExpensesLoading) setState(() => _loadingDetailType = 'expenses');
        if (state is CashierPaymentsLoading) setState(() => _loadingDetailType = 'payments');
        if (state is CashierRefundsLoading) setState(() => _loadingDetailType = 'refunds');

        // ── Détails chargés → dialog ─────────
        if (state is CashierExpensesLoaded && _selectedCashier != null) {
          setState(() => _loadingDetailType = null);
          showDialog(
            context: context,
            builder: (_) => CashierExpensesDialog(cashier: _selectedCashier!, expenses: state.expenses),
          );
        }
        if (state is CashierPaymentsLoaded && _selectedCashier != null) {
          setState(() => _loadingDetailType = null);
          showDialog(
            context: context,
            builder: (_) => CashierPaymentsDialog(cashier: _selectedCashier!, payments: state.payments),
          );
        }
        if (state is CashierRefundsLoaded && _selectedCashier != null) {
          setState(() => _loadingDetailType = null);
          showDialog(
            context: context,
            builder: (_) => CashierRefundsDialog(cashier: _selectedCashier!, refunds: state.refunds),
          );
        }
      },
      builder: (context, state) {
        final cashiers = _lastCashiers;
        final isLoading = state is CashierLoading;

        return BaseScreenLayout(
          header: ScreenHeader(
            title: AppTexts.cashierTitle,
            subtitle: _buildSubtitle(cashiers.length),
            icon: FontAwesomeIcons.cashRegister,
            actions: [
              if (_lastCashiers.any((c) => !c.isClosed)) ...[
                ActionButton(
                  label: 'Clôture',
                  icon: FontAwesomeIcons.lock,
                  variant: ActionButtonVariant.outlined,
                  size: ActionButtonSize.small,
                  onPressed: _closeCashier,
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              ActionButton(
                label: _showFilters ? 'Fermer' : AppTexts.filter,
                icon: _showFilters ? FontAwesomeIcons.xmark : FontAwesomeIcons.filter,
                variant: ActionButtonVariant.outlined,
                size: ActionButtonSize.small,
                onPressed: () => setState(() => _showFilters = !_showFilters),
              ),
              const SizedBox(width: AppSpacing.sm),
              CashierExportMenu(
                cashiers: cashiers,
                isExporting: _isExporting,
                filterStart: _filterStart,
                filterEnd: _filterEnd,
              ),
            ],
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Filtres rapides + Stats (paddés) ───────
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _QuickFilters(activeStart: _filterStart, activeEnd: _filterEnd),
                    if (cashiers.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      CashierStatsBanner(cashiers: cashiers),
                    ],
                    const SizedBox(height: AppSpacing.md),
                  ],
                ),
              ),

              // ── Filtre avancé (pleine largeur) ─────────
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                child: _showFilters
                    ? _FilterBar(onClose: () => setState(() => _showFilters = false))
                    : const SizedBox.shrink(),
              ),

              // ── Liste (padding horizontal intégré) ─────
              Expanded(
                child: ContentSwitcher<Cashier>(
                  data: cashiers,
                  isLoading: isLoading,
                  error: state is CashierError ? state.message : null,
                  emptyIcon: FontAwesomeIcons.boxOpen,
                  emptyMessage: AppTexts.cashierEmptyTitle,
                  emptySubtitle: AppTexts.cashierEmptySubtitle,
                  onRetry: () => context.read<CashierBloc>().add(CashierInit()),
                  onBuildSuccess: (items) => CashierListView(
                    cashiers: items,
                    onViewExpenses: _viewExpenses,
                    onViewPayments: _viewPayments,
                    onViewRefunds: _viewRefunds,
                    loadingCashierId: _selectedCashier?.id,
                    loadingDetailType: _loadingDetailType,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSubtitle(int count) => Text(
    '$count caisse${count > 1 ? 's' : ''}',
    style: const TextStyle(fontFamily: 'Sora', fontSize: 13, color: AppColors.textSecondary),
  );
}

// ─────────────────────────────────────────────
//  QUICK FILTERS
// ─────────────────────────────────────────────

class _QuickFilters extends StatelessWidget {
  const _QuickFilters({required this.activeStart, required this.activeEnd});

  final DateTime? activeStart;
  final DateTime? activeEnd;

  bool _isActive(DateTime start, DateTime end) {
    if (activeStart == null || activeEnd == null) return false;
    return activeStart!.year == start.year &&
        activeStart!.month == start.month &&
        activeStart!.day == start.day &&
        activeEnd!.year == end.year &&
        activeEnd!.month == end.month &&
        activeEnd!.day == end.day;
  }

  bool get _isAll => activeStart == null && activeEnd == null;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);

    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    final monthStart = DateTime(now.year, now.month, 1);

    return Row(
      children: [
        _QuickChip(label: 'Tout', isActive: _isAll, onTap: () => context.read<CashierBloc>().add(CashierInit())),
        const SizedBox(width: AppSpacing.sm),
        _QuickChip(
          label: "Aujourd'hui",
          isActive: _isActive(today, todayEnd),
          onTap: () => context.read<CashierBloc>().add(CashierFilter(start: today, end: todayEnd)),
        ),
        const SizedBox(width: AppSpacing.sm),
        _QuickChip(
          label: 'Cette semaine',
          isActive: _isActive(weekStart, now),
          onTap: () => context.read<CashierBloc>().add(CashierFilter(start: weekStart, end: now)),
        ),
        const SizedBox(width: AppSpacing.sm),
        _QuickChip(
          label: 'Ce mois',
          isActive: _isActive(monthStart, now),
          onTap: () => context.read<CashierBloc>().add(CashierFilter(start: monthStart, end: now)),
        ),
      ],
    );
  }
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({required this.label, required this.isActive, required this.onTap});

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: isActive ? AppColors.accent.withValues(alpha: 0.15) : AppColors.bgSurface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: isActive ? AppColors.accent.withValues(alpha: 0.5) : AppColors.border),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 12,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              color: isActive ? AppColors.accent : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  FILTER BAR (filtre avancé par dates)
// ─────────────────────────────────────────────

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.onClose});
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: const Padding(padding: EdgeInsets.all(AppSpacing.xl), child: CashierFilterForm()),
    );
  }
}
