part of 'expense_screen.dart';

// ─────────────────────────────────────────────
//  EXPENSE CONTENT
// ─────────────────────────────────────────────

class _ExpenseContent extends StatelessWidget {
  const _ExpenseContent({required this.items, required this.isLoading, this.error, this.onRetry});

  final List<Expense> items;
  final bool isLoading;
  final String? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
        return AppTable<Expense>(
          columns: _expenseColumns,
          items: items,
          isLoading: isLoading,
          error: error,
          onRetry: onRetry,
          emptyIcon: Icons.receipt_outlined,
          emptyTitle: AppTexts.expenseEmpty,
          emptySubtitle: AppTexts.expenseEmptySubtitle,
          emptyAction: FilledButton.icon(
            onPressed: () => _ExpenseFormDialog.show(context),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text(AppTexts.add),
          ),
          actionsWidth: 72,
          actionsBuilder: (e) {
            final isAdmin = sl<UserService>().isAdmin;
            // Un remboursement suit sa vente : ni modifiable ni supprimable ici.
            final canEdit = !e.isRefund;
            final canDelete = isAdmin && !e.isRefund;
            return [
              if (canEdit)
                AppTableAction(
                  icon: Icons.edit_outlined,
                  hoverColor: AppColors.accent,
                  tooltip: AppTexts.edit,
                  onTap: () => _ExpenseFormDialog.show(context, expense: e),
                )
              else
                const SizedBox(width: AppTableAction.size),
              const SizedBox(width: AppSpacing.xs),
              if (canDelete)
                AppTableAction(
                  icon: Icons.delete_outline_rounded,
                  hoverColor: AppColors.danger,
                  tooltip: AppTexts.delete,
                  onTap: () => showConfirmDialog(
                    context: context,
                    title: AppTexts.delete,
                    message: AppTexts.expenseDeleteConfirm,
                    isDanger: true,
                    onConfirm: () =>
                        context.read<ExpenseBloc>().add(DeleteExpenseRequested(e.id)),
                  ),
                )
              else
                const SizedBox(width: AppTableAction.size),
            ];
          },
        );
  }
}

// ─────────────────────────────────────────────
//  COLONNES
// ─────────────────────────────────────────────

final _expenseColumns = <AppTableColumn<Expense>>[
  AppTableColumn(
    label: AppTexts.expenseDate,
    width: const AppColumnWidth.intrinsic(),
    sortKey: (e) => e.createdAt,
    cellBuilder: (e) => Text(
      DateFormat('dd/MM/yyyy', 'fr_FR').format(e.createdAt),
      style: AppTextStyles.body,
    ),
  ),
  AppTableColumn(
    label: AppTexts.expenseCategory,
    width: const AppColumnWidth.intrinsic(max: 200),
    cellBuilder: (e) => Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.bgElevated,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          e.category,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    ),
  ),
  AppTableColumn(
    label: AppTexts.expenseDescription,
    flex: 3,
    cellBuilder: (e) => Text(
      e.description ?? '—',
      style: e.description != null
          ? AppTextStyles.bodyMedium
          : AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted),
      overflow: TextOverflow.ellipsis,
    ),
  ),
  AppTableColumn(
    label: AppTexts.expensePaymentMethod,
    width: const AppColumnWidth.intrinsic(),
    cellBuilder: (e) => Text(e.paymentMethod.label, style: AppTextStyles.body),
  ),
  AppTableColumn(
    label: AppTexts.expenseAmount,
    width: const AppColumnWidth.intrinsic(min: 80, max: 160),
    alignment: Alignment.centerRight,
    sortKey: (e) => e.amount,
    cellBuilder: (e) => Text(
      Convert.numberToDisplay(e.amount),
      style: AppTextStyles.amount.copyWith(color: AppColors.danger),
    ),
  ),
];
