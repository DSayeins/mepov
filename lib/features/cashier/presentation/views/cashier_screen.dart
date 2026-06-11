import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_refresh_button.dart';
import 'package:mepov/features/cashier/presentation/bloc/cashier_bloc.dart';

// ─────────────────────────────────────────────
//  CASHIER SCREEN
// ─────────────────────────────────────────────

class CashierScreen extends StatelessWidget {
  const CashierScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CashierBloc>()..add(const LoadCashierRequested()),
      child: const _CashierView(),
    );
  }
}

// ─────────────────────────────────────────────
//  VIEW
// ─────────────────────────────────────────────

class _CashierView extends StatelessWidget {
  const _CashierView();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          const SizedBox(height: AppSpacing.xl),
          Expanded(child: _buildBody(context)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppTexts.cashierTitle, style: AppTextStyles.h1),
            const SizedBox(height: AppSpacing.xs),
            BlocBuilder<CashierBloc, CashierState>(
              buildWhen: (_, curr) => curr is CashierLoaded || curr is CashierLoading,
              builder: (context, state) {
                if (state is! CashierLoaded) return const SizedBox.shrink();
                final count = state.entries.length;
                return Text('$count opération${count > 1 ? "s" : ""}', style: AppTextStyles.bodySm);
              },
            ),
          ],
        ),
        const Spacer(),
        AppRefreshButton(
          onTap: () => context.read<CashierBloc>().add(const LoadCashierRequested()),
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context) {
    return BlocBuilder<CashierBloc, CashierState>(
      builder: (context, state) {
        if (state is CashierLoading || state is CashierInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is CashierFailure) {
          return Center(child: Text(state.message, style: AppTextStyles.body));
        }
        if (state is CashierLoaded) {
          if (state.entries.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.account_balance_wallet_outlined, size: 48, color: AppColors.textMuted),
                  const SizedBox(height: AppSpacing.md),
                  Text(AppTexts.cashierEmptyTitle, style: AppTextStyles.h3),
                  const SizedBox(height: AppSpacing.xs),
                  Text(AppTexts.cashierEmptySubtitle, style: AppTextStyles.bodySm),
                ],
              ),
            );
          }

          final grouped = <DateTime, List<CashierEntry>>{};
          for (final entry in state.entries) {
            final day = DateTime(entry.createdAt.year, entry.createdAt.month, entry.createdAt.day);
            grouped.putIfAbsent(day, () => []).add(entry);
          }
          final sortedDays = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

          return ListView.separated(
            itemCount: sortedDays.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (_, i) => _DaySection(
              date: sortedDays[i],
              entries: grouped[sortedDays[i]]!,
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

// ─────────────────────────────────────────────
//  DAY SECTION
// ─────────────────────────────────────────────

class _DaySection extends StatelessWidget {
  const _DaySection({required this.date, required this.entries});

  final DateTime date;
  final List<CashierEntry> entries;

  int get _totalPayments => entries.fold(0, (s, e) => s + e.payment);
  int get _totalExpenses => entries.fold(0, (s, e) => s + e.expense);
  int get _totalRefunds  => entries.fold(0, (s, e) => s + e.refund);
  int get _net           => entries.fold(0, (s, e) => s + e.net);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDayHeader(),
          const Divider(height: 1),
          ...entries.asMap().entries.map((e) => Column(
            children: [
              _EntryTile(entry: e.value),
              if (e.key < entries.length - 1)
                const Divider(height: 1, color: AppColors.divider),
            ],
          )),
        ],
      ),
    );
  }

  Widget _buildDayHeader() {
    final label = DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(date);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label[0].toUpperCase() + label.substring(1),
              style: AppTextStyles.bodyMedium,
            ),
          ),
          _DayStat(label: AppTexts.cashierPayment, amount: _totalPayments, color: AppColors.success),
          const SizedBox(width: AppSpacing.lg),
          _DayStat(label: AppTexts.cashierExpense, amount: _totalExpenses, color: AppColors.danger),
          const SizedBox(width: AppSpacing.lg),
          _DayStat(label: AppTexts.cashierRefund, amount: _totalRefunds, color: AppColors.warning),
          const SizedBox(width: AppSpacing.lg),
          _DayStat(label: AppTexts.cashierTotal, amount: _net, color: _net >= 0 ? AppColors.success : AppColors.danger),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  DAY STAT
// ─────────────────────────────────────────────

class _DayStat extends StatelessWidget {
  const _DayStat({required this.label, required this.amount, required this.color});

  final String label;
  final int amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.6),
        ),
        const SizedBox(height: 2),
        Text(Convert.numberToDisplay(amount), style: AppTextStyles.amount.copyWith(color: color)),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  ENTRY TILE
// ─────────────────────────────────────────────

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry});

  final CashierEntry entry;

  static const double _colWidth = 110;

  @override
  Widget build(BuildContext context) {
    final time = DateFormat('HH:mm', 'fr_FR').format(entry.createdAt);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      child: Row(
        children: [
          Text(time, style: AppTextStyles.bodySm),
          const Spacer(),
          _AmountCell(amount: entry.payment, color: AppColors.success, width: _colWidth),
          _AmountCell(amount: entry.expense, color: AppColors.danger,  width: _colWidth),
          _AmountCell(amount: entry.refund,  color: AppColors.warning, width: _colWidth),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  AMOUNT CELL
// ─────────────────────────────────────────────

class _AmountCell extends StatelessWidget {
  const _AmountCell({required this.amount, required this.color, required this.width});

  final int amount;
  final Color color;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Text(
        amount > 0 ? Convert.numberToDisplay(amount) : '—',
        style: amount > 0
            ? AppTextStyles.amount.copyWith(color: color)
            : AppTextStyles.bodySm,
        textAlign: TextAlign.right,
      ),
    );
  }
}
