import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/helpers/input_formatters.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/models/expense_category.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_confirm_dialog.dart';
import 'package:mepov/cores/widgets/app_form_field.dart';
import 'package:mepov/cores/widgets/app_refresh_button.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/cores/widgets/app_table.dart';
import 'package:mepov/features/expense/presentation/bloc/expense_bloc.dart';
import 'package:mepov/features/expense_category/presentation/bloc/expense_category_bloc.dart';
import 'package:mepov/features/expense_category/presentation/views/expense_category_table.dart';
import 'package:uuid/uuid.dart';

part 'expense_table.dart';
part 'expense_form_dialog.dart';

// ─────────────────────────────────────────────
//  EXPENSE SCREEN
// ─────────────────────────────────────────────

class ExpenseScreen extends StatelessWidget {
  const ExpenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<ExpenseBloc>()..add(const LoadExpensesRequested())),
        BlocProvider(create: (_) => sl<ExpenseCategoryBloc>()..add(const LoadExpenseCategoriesRequested())),
      ],
      child: BlocListener<ExpenseBloc, ExpenseState>(
        listener: (context, state) {
          if (state is ExpenseFailure) {
            context.showSnackBar(state.message, type: SnackBarType.error);
          } else if (state is ExpenseExported) {
            context.showSnackBar(AppTexts.exportSuccess, type: SnackBarType.success);
          }
        },
        child: const _ExpenseTabs(),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  TABS
// ─────────────────────────────────────────────

class _ExpenseTabs extends StatefulWidget {
  const _ExpenseTabs();

  @override
  State<_ExpenseTabs> createState() => _ExpenseTabsState();
}

class _ExpenseTabsState extends State<_ExpenseTabs> {
  bool _showCategories = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildToggleBar(),
        const Divider(height: 1),
        Expanded(child: _showCategories ? const ExpenseCategoryContent() : const _ExpenseView()),
      ],
    );
  }

  Widget _buildToggleBar() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
      color: AppColors.bgSurface,
      child: Row(
        children: [
          _TabButton(
            label: AppTexts.expenseTitle,
            icon: Icons.receipt_outlined,
            active: !_showCategories,
            onTap: () => setState(() => _showCategories = false),
          ),
          const SizedBox(width: AppSpacing.xs),
          _TabButton(
            label: AppTexts.expenseCategoryTab,
            icon: Icons.label_outline_rounded,
            active: _showCategories,
            onTap: () => setState(() => _showCategories = true),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  TAB BUTTON
// ─────────────────────────────────────────────

class _TabButton extends StatelessWidget {
  const _TabButton({required this.label, required this.icon, required this.active, required this.onTap});

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            color: active ? AppColors.accentSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: active ? AppColors.accent : AppColors.textMuted),
              const SizedBox(width: AppSpacing.xs),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                  color: active ? AppColors.accent : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  VIEW
// ─────────────────────────────────────────────

class _ExpenseView extends StatefulWidget {
  const _ExpenseView();

  @override
  State<_ExpenseView> createState() => _ExpenseViewState();
}

class _ExpenseViewState extends State<_ExpenseView> {
  _ExpenseDatePreset? _datePreset;
  String? _categoryFilter;

  List<Expense> _applyFilter(List<Expense> all) {
    var result = all;
    if (_datePreset != null) {
      final range = _datePreset!.range;
      result = result.where((e) => !e.createdAt.isBefore(range.$1) && e.createdAt.isBefore(range.$2)).toList();
    }
    if (_categoryFilter != null) {
      result = result.where((e) => e.category == _categoryFilter).toList();
    }
    return result;
  }

  List<Expense> _fromState(ExpenseState state) => switch (state) {
    ExpenseLoaded(:final expenses) => expenses,
    ExpenseExporting(:final expenses) => expenses,
    ExpenseExported(:final expenses) => expenses,
    _ => <Expense>[],
  };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExpenseBloc, ExpenseState>(
      builder: (context, state) {
        final all = _fromState(state);
        final filtered = _applyFilter(all);
        final isExporting = state is ExpenseExporting;

        return Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context, filtered, isExporting),
              const SizedBox(height: AppSpacing.lg),
              _buildDateFilters(),
              const SizedBox(height: AppSpacing.xs),
              _buildCategoryFilters(context),
              const SizedBox(height: AppSpacing.lg),
              Expanded(
                child: _ExpenseContent(items: filtered, isLoading: state is ExpenseLoading || state is ExpenseInitial),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, List<Expense> filtered, bool isExporting) {
    final n = filtered.length;
    final canExport = !isExporting && filtered.isNotEmpty;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppTexts.expenseTitle, style: AppTextStyles.h1),
            const SizedBox(height: AppSpacing.xs),
            Text('$n dépense${n != 1 ? "s" : ""}', style: AppTextStyles.bodySm),
          ],
        ),
        const Spacer(),
        OutlinedButton.icon(
          onPressed: canExport
              ? () => context.read<ExpenseBloc>().add(ExportExpenseCategorySummaryRequested(filtered))
              : null,
          icon: const Icon(Icons.bar_chart_rounded, size: 16),
          label: const Text(AppTexts.expenseCategory),
        ),
        const SizedBox(width: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: canExport ? () => context.read<ExpenseBloc>().add(ExportExpensesRequested(filtered)) : null,
          icon: isExporting
              ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 1.5))
              : const Icon(Icons.download_rounded, size: 16),
          label: const Text(AppTexts.export),
        ),
        const SizedBox(width: AppSpacing.sm),
        AppRefreshButton(onTap: () => context.read<ExpenseBloc>().add(const LoadExpensesRequested())),
        const SizedBox(width: AppSpacing.lg),
        FilledButton.icon(
          onPressed: () => _ExpenseFormDialog.show(context),
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text(AppTexts.add),
        ),
      ],
    );
  }

  Widget _buildDateFilters() {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: _ExpenseDatePreset.values.map((preset) {
        final active = _datePreset == preset;
        return _ExpenseDateChip(
          label: preset.label,
          active: active,
          onTap: () => setState(() => _datePreset = active ? null : preset),
        );
      }).toList(),
    );
  }

  Widget _buildCategoryFilters(BuildContext context) {
    return BlocBuilder<ExpenseCategoryBloc, ExpenseCategoryState>(
      builder: (context, state) {
        final categories = state is ExpenseCategoryLoaded ? state.categories : <ExpenseCategory>[];
        if (categories.isEmpty) return const SizedBox.shrink();
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: categories.map((c) {
            final active = _categoryFilter == c.name;
            return _ExpenseDateChip(
              label: c.name,
              active: active,
              onTap: () => setState(() => _categoryFilter = active ? null : c.name),
            );
          }).toList(),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  DATE PRESET
// ─────────────────────────────────────────────

enum _ExpenseDatePreset { today, yesterday, thisWeek, thisMonth, thisYear }

extension _ExpenseDatePresetX on _ExpenseDatePreset {
  String get label => switch (this) {
    _ExpenseDatePreset.today => AppTexts.dateToday,
    _ExpenseDatePreset.yesterday => AppTexts.dateYesterday,
    _ExpenseDatePreset.thisWeek => AppTexts.dateThisWeek,
    _ExpenseDatePreset.thisMonth => AppTexts.dateThisMonth,
    _ExpenseDatePreset.thisYear => AppTexts.dateThisYear,
  };

  (DateTime, DateTime) get range {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return switch (this) {
      _ExpenseDatePreset.today => (today, today.add(const Duration(days: 1))),
      _ExpenseDatePreset.yesterday => (today.subtract(const Duration(days: 1)), today),
      _ExpenseDatePreset.thisWeek => (
        today.subtract(Duration(days: today.weekday - 1)),
        today.add(const Duration(days: 1)),
      ),
      _ExpenseDatePreset.thisMonth => (DateTime(now.year, now.month), today.add(const Duration(days: 1))),
      _ExpenseDatePreset.thisYear => (DateTime(now.year), today.add(const Duration(days: 1))),
    };
  }
}

// ─────────────────────────────────────────────
//  DATE FILTER CHIP
// ─────────────────────────────────────────────

class _ExpenseDateChip extends StatelessWidget {
  const _ExpenseDateChip({required this.label, required this.active, required this.onTap});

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
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            color: active ? AppColors.accentSoft : AppColors.bgElevated,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: active ? AppColors.accent.withValues(alpha: 0.4) : AppColors.border),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: active ? AppColors.accent : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
