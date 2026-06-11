import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/expense_category.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_confirm_dialog.dart';
import 'package:mepov/cores/widgets/app_table.dart';
import 'package:mepov/features/expense_category/presentation/bloc/expense_category_bloc.dart';
import 'package:mepov/features/expense_category/presentation/views/expense_category_form_dialog.dart';

class ExpenseCategoryContent extends StatelessWidget {
  const ExpenseCategoryContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExpenseCategoryBloc, ExpenseCategoryState>(
      builder: (context, state) {
        final items = state is ExpenseCategoryLoaded ? state.categories : <ExpenseCategory>[];
        final isLoading = state is ExpenseCategoryLoading || state is ExpenseCategoryInitial;

        return AppTable<ExpenseCategory>(
          columns: _categoryColumns,
          items: items,
          isLoading: isLoading,
          emptyIcon: Icons.label_outline_rounded,
          emptyTitle: AppTexts.expenseCategoryEmpty,
          emptySubtitle: AppTexts.expenseCategoryEmptySubtitle,
          emptyAction: FilledButton.icon(
            onPressed: () => ExpenseCategoryFormDialog.show(context),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text(AppTexts.add),
          ),
          actionsWidth: 72,
          actionsBuilder: (c) => [
            AppTableAction(
              icon: Icons.edit_outlined,
              hoverColor: AppColors.accent,
              tooltip: AppTexts.edit,
              onTap: () => ExpenseCategoryFormDialog.show(context, category: c),
            ),
            const SizedBox(width: AppSpacing.xs),
            AppTableAction(
              icon: Icons.delete_outline_rounded,
              hoverColor: AppColors.danger,
              tooltip: AppTexts.delete,
              onTap: () => showConfirmDialog(
                context: context,
                title: AppTexts.delete,
                message: AppTexts.expenseCategoryDeleteConfirm,
                isDanger: true,
                onConfirm: () => context
                    .read<ExpenseCategoryBloc>()
                    .add(DeleteExpenseCategoryRequested(c.id)),
              ),
            ),
          ],
        );
      },
    );
  }
}

final _categoryColumns = <AppTableColumn<ExpenseCategory>>[
  AppTableColumn(
    label: AppTexts.expenseCategoryName,
    flex: 4,
    cellBuilder: (c) => Text(c.name, style: AppTextStyles.bodyMedium),
  ),
  AppTableColumn(
    label: AppTexts.expenseDate,
    flex: 2,
    cellBuilder: (c) => Text(
      DateFormat('dd/MM/yyyy', 'fr_FR').format(c.createdAt),
      style: AppTextStyles.body,
    ),
  ),
];
