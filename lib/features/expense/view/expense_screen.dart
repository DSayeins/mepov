import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/models/expense_summary.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/features/expense/view/bloc/expense_bloc.dart';
import 'package:mepov/features/expense/view/components/expense_create_form.dart';
import 'package:mepov/features/expense/view/components/expense_list_view.dart';

// ─────────────────────────────────────────────
//  EXPENSE SCREEN
// ─────────────────────────────────────────────

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key, this.user});

  final User? user;

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> with NotificationMixin<ExpenseScreen> {
  final _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    context.read<ExpenseBloc>().add(const ExpenseInit());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreenLayout(
      header: ScreenHeader(
        title: AppTexts.expenseTitle,
        subtitle: _buildSubtitle(),
        icon: FontAwesomeIcons.receipt,
        actions: [
          ActionButton(
            label: AppTexts.add,
            icon: FontAwesomeIcons.plus,
            onPressed: _openCreateForm,
            size: ActionButtonSize.small,
          ),
          const SizedBox(width: AppSpacing.sm),
          ActionButton(
            label: 'Résumé',
            icon: FontAwesomeIcons.chartPie,
            onPressed: _openSummary,
            variant: ActionButtonVariant.outlined,
            size: ActionButtonSize.small,
          ),
          const SizedBox(width: AppSpacing.sm),
          ActionButton(
            label: AppTexts.export,
            icon: FontAwesomeIcons.fileExcel,
            onPressed: _exportExcel,
            variant: ActionButtonVariant.outlined,
            size: ActionButtonSize.small,
          ),
        ],
      ),
      body: Column(
        children: [
          AppSearchBar(
            controller: _searchController,
            hint: 'Rechercher une dépense...',
            onChanged: (query) {
              setState(() => _isSearching = query.isNotEmpty);
              context.read<ExpenseBloc>().add(ExpenseSearch(query));
            },
            onClear: () {
              setState(() => _isSearching = false);
              context.read<ExpenseBloc>().add(const ExpenseSearch(''));
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: _buildPeriodFilters(),
          ),
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: _buildKpiBar(),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  // ── Subtitle ──────────────────────────────

  Widget _buildSubtitle() {
    return BlocBuilder<ExpenseBloc, ExpenseState>(
      builder: (context, state) {
        final count = state is ExpenseLoaded ? state.expenses.length : 0;
        return Text(
          '$count dépense${count > 1 ? 's' : ''}',
          style: const TextStyle(
            fontFamily: 'Sora',
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
          ),
        );
      },
    );
  }

  // ── Content ───────────────────────────────

  Widget _buildContent() {
    return BlocConsumer<ExpenseBloc, ExpenseState>(
      // Ne pas reconstruire la liste quand le résumé charge / arrive
      buildWhen: (_, current) => current is! ExpenseSummaryLoading && current is! ExpenseSummaryLoaded,
      listener: (context, state) {
        if (state is ExpenseError) {
          showError(state.message);
        } else if (state is ExpenseSuccess) {
          showSuccess(AppTexts.successSave);
        } else if (state is ExpenseExportSuccess) {
          showSuccess(AppTexts.exportSuccess);
        } else if (state is ExpenseSummaryLoaded) {
          _showSummaryDialog(state.summary);
        }
      },
      builder: (context, state) {
        return ContentSwitcher<Expense>(
          data: state is ExpenseLoaded ? state.expenses : const <Expense>[],
          isLoading: state is ExpenseLoading,
          error: state is ExpenseError ? state.message : null,
          emptyMessage: _isSearching ? 'Aucun résultat' : AppTexts.noData,
          emptyIcon: FontAwesomeIcons.receipt,
          emptySubtitle: _isSearching ? null : 'Les dépenses enregistrées apparaîtront ici',
          onRetry: () => context.read<ExpenseBloc>().add(const ExpenseInit()),
          onBuildSuccess: (expenses) => ExpenseListView(expenses: expenses, user: widget.user),
        );
      },
    );
  }

  // ── Period filters ────────────────────────

  Widget _buildPeriodFilters() {
    return BlocBuilder<ExpenseBloc, ExpenseState>(
      buildWhen: (_, s) => s is ExpenseLoaded,
      builder: (context, state) {
        final current = context.read<ExpenseBloc>().period;
        return Row(
          children: ExpensePeriod.values.map((p) {
            final isActive = current == p;
            return Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: _PeriodChip(
                label: _periodLabel(p),
                active: isActive,
                onTap: () => context.read<ExpenseBloc>().add(ExpenseFilterPeriod(p)),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  String _periodLabel(ExpensePeriod p) => switch (p) {
        ExpensePeriod.all => 'Tout',
        ExpensePeriod.today => "Aujourd'hui",
        ExpensePeriod.week => 'Cette semaine',
        ExpensePeriod.month => 'Ce mois',
      };

  // ── KPI bar ───────────────────────────────

  Widget _buildKpiBar() {
    return BlocBuilder<ExpenseBloc, ExpenseState>(
      buildWhen: (_, s) => s is ExpenseLoaded,
      builder: (context, state) {
        final expenses = state is ExpenseLoaded ? state.expenses : <Expense>[];
        final total = expenses.fold(0, (s, e) => s + e.amount);
        final count = expenses.length;

        return DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.bgElevated,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
            child: Row(
              children: [
                const Icon(FontAwesomeIcons.receipt, size: 11, color: AppColors.textMuted),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  '$count dépense${count > 1 ? 's' : ''}',
                  style: const TextStyle(
                    fontFamily: 'Sora', fontSize: 12, color: AppColors.textSecondary,
                  ),
                ),
                const Spacer(),
                const Text(
                  'Total',
                  style: TextStyle(
                    fontFamily: 'Sora', fontSize: 11, color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Text(
                  Convert.intToCurrency(total),
                  style: const TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.danger,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Actions ───────────────────────────────

  void _openCreateForm() {
    showDialog(
      context: context,
      builder: (ctx) => BlocProvider.value(
        value: context.read<ExpenseBloc>(),
        child: const ExpenseCreateForm(),
      ),
    );
  }

  void _exportExcel() {
    context.read<ExpenseBloc>().add(const ExpenseExportToExcel());
  }

  void _openSummary() {
    context.read<ExpenseBloc>().add(const ExpenseGetSummary());
  }

  void _showSummaryDialog(List<ExpenseSummary> summary) {
    showDialog(
      context: context,
      builder: (ctx) => _ExpenseSummaryDialog(summary: summary),
    );
  }
}

// ─────────────────────────────────────────────
//  PERIOD CHIP
// ─────────────────────────────────────────────

class _PeriodChip extends StatelessWidget {
  const _PeriodChip({required this.label, required this.active, required this.onTap});
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs + 2),
          decoration: BoxDecoration(
            color: active ? AppColors.danger.withValues(alpha: 0.15) : AppColors.bgElevated,
            borderRadius: BorderRadius.circular(AppRadius.full),
            border: Border.all(
              color: active ? AppColors.danger.withValues(alpha: 0.4) : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 11,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active ? AppColors.danger : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  EXPENSE SUMMARY DIALOG
// ─────────────────────────────────────────────

class _ExpenseSummaryDialog extends StatelessWidget {
  const _ExpenseSummaryDialog({required this.summary});

  final List<ExpenseSummary> summary;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.bgSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 520),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Header ──
              Row(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.danger.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(FontAwesomeIcons.chartPie, size: 16, color: AppColors.danger),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Résumé des dépenses', style: AppTextStyles.h3),
                        Text('Regroupement par description', style: AppTextStyles.bodySmall),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(FontAwesomeIcons.xmark, size: 16, color: AppColors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              const Divider(color: AppColors.border, height: 1),
              const SizedBox(height: AppSpacing.md),

              // ── List ──
              if (summary.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: Text('Aucune donnée disponible', style: TextStyle(color: AppColors.textMuted)),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: summary.length,
                    separatorBuilder: (_, _) => const Divider(color: AppColors.border, height: 1),
                    itemBuilder: (context, index) {
                      final item = summary[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(item.description, style: AppTextStyles.bodyStrong),
                            ),
                            Text(
                              Convert.intToCurrency(item.amount),
                              style: AppTextStyles.bodyStrong.copyWith(color: AppColors.danger),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
