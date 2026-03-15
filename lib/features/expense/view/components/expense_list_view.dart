import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/delete_confirmation_dialog.dart';
import 'package:mepov/features/expense/view/bloc/expense_bloc.dart';
import 'package:mepov/features/expense/view/components/expense_edit_form.dart';

// ─────────────────────────────────────────────
//  EXPENSE LIST VIEW
// ─────────────────────────────────────────────

class ExpenseListView extends StatelessWidget {
  const ExpenseListView({super.key, required this.expenses, this.user});

  final List<Expense> expenses;
  final User? user;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      itemCount: expenses.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) => _ExpenseItem(expense: expenses[index], isAdmin: user?.isAdmin ?? false),
    );
  }
}

// ─────────────────────────────────────────────
//  EXPENSE ITEM
// ─────────────────────────────────────────────

class _ExpenseItem extends StatefulWidget {
  const _ExpenseItem({required this.expense, required this.isAdmin});

  final Expense expense;
  final bool isAdmin;

  @override
  State<_ExpenseItem> createState() => _ExpenseItemState();
}

class _ExpenseItemState extends State<_ExpenseItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: _hovered ? AppColors.bgElevated : AppColors.bgSurface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: _hovered ? AppColors.danger.withValues(alpha: 0.25) : AppColors.border,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Row(
            children: [
              // ── Date badge ──
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(FontAwesomeIcons.calendarDay, size: 12, color: AppColors.danger),
                      const SizedBox(height: 4),
                      Text(
                        Convert.dateToString(widget.expense.date),
                        style: AppTextStyles.label.copyWith(color: AppColors.danger, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.lg),

              // ── Description ──
              Expanded(
                child: Text(widget.expense.description, style: AppTextStyles.bodyStrong),
              ),
              const SizedBox(width: AppSpacing.lg),

              // ── Amount ──
              Text(
                Convert.intToCurrency(widget.expense.amount),
                style: AppTextStyles.bodyStrong.copyWith(color: AppColors.danger),
              ),

              // ── Actions (admin uniquement) ──
              if (widget.isAdmin) ...[
                const SizedBox(width: AppSpacing.md),
                _EditButton(expense: widget.expense),
                const SizedBox(width: AppSpacing.xs),
                _DeleteButton(expense: widget.expense),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  EDIT BUTTON
// ─────────────────────────────────────────────

class _EditButton extends StatelessWidget {
  const _EditButton({required this.expense});
  final Expense expense;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => showDialog(
        context: context,
        builder: (_) => BlocProvider.value(
          value: context.read<ExpenseBloc>(),
          child: ExpenseEditForm(expense: expense),
        ),
      ),
      icon: const Icon(FontAwesomeIcons.pen, size: 13),
      color: AppColors.accent,
      tooltip: 'Modifier',
      style: IconButton.styleFrom(
        backgroundColor: AppColors.accent.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  DELETE BUTTON
// ─────────────────────────────────────────────

class _DeleteButton extends StatelessWidget {
  const _DeleteButton({required this.expense});

  final Expense expense;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () async {
        final confirmed = await showDeleteConfirmation(
          context: context,
          title: 'Supprimer la dépense',
          message: 'Voulez-vous supprimer « ${expense.description} » ?',
        );
        if (confirmed && context.mounted) {
          context.read<ExpenseBloc>().add(ExpenseDelete(expense.id));
        }
      },
      icon: const Icon(FontAwesomeIcons.trash, size: 14),
      color: AppColors.danger,
      tooltip: 'Supprimer',
      style: IconButton.styleFrom(
        backgroundColor: AppColors.danger.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
      ),
    );
  }
}
