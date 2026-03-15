import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/transaction_history.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/features/transaction_history/view/bloc/transaction_history_bloc.dart';
import 'package:mepov/features/transaction_history/view/components/transaction_history_list_view.dart';
import 'package:mepov/features/transaction_history/view/components/transaction_history_search_view.dart';

// ─────────────────────────────────────────────
//  TRANSACTION HISTORY SCREEN
// ─────────────────────────────────────────────

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() => _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen>
    with NotificationMixin<TransactionHistoryScreen> {
  @override
  void initState() {
    super.initState();
    context.read<TransactionHistoryBloc>().add(const TransactionHistoryInit());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TransactionHistoryBloc, TransactionHistoryState>(
      listener: (context, state) {
        if (state is TransactionHistoryError) showError(state.message);
        if (state is TransactionHistoryExported) showSuccess('Fichier Excel exporté avec succès');
      },
      child: BlocBuilder<TransactionHistoryBloc, TransactionHistoryState>(
        builder: (context, state) {
          final bloc = context.read<TransactionHistoryBloc>();
          final transactions = state is TransactionHistoryLoaded ? state.transactions : <TransactionHistory>[];
          final isLoading = state is TransactionHistoryLoading;
          final isExporting = state is TransactionHistoryExporting;

          return ColoredBox(
            color: AppColors.bgBase,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Header ──────────────────────
                _Header(
                  count: transactions.length,
                  isExporting: isExporting,
                  hasData: transactions.isNotEmpty,
                  onExport: () => context
                      .read<TransactionHistoryBloc>()
                      .add(TransactionHistoryExport(transactions)),
                ),

                const Divider(height: 1, color: AppColors.border),

                // ── KPIs ────────────────────────
                _KpiBar(bloc: bloc, isLoading: isLoading),

                const Divider(height: 1, color: AppColors.border),

                // ── Filters ─────────────────────
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                  child: TransactionHistorySearchView(),
                ),

                const Divider(height: 1, color: AppColors.border),

                // ── List ────────────────────────
                Expanded(
                  child: ContentSwitcher<TransactionHistory>(
                    data: transactions,
                    isLoading: isLoading || isExporting,
                    error: state is TransactionHistoryError ? state.message : null,
                    emptyMessage: 'Aucune transaction trouvée',
                    onBuildSuccess: (items) => TransactionHistoryListView(
                      transactions: items,
                      onPaymentTap: (_) => showInfo('Fonctionnalité à implémenter'),
                    ),
                    onRetry: () => context
                        .read<TransactionHistoryBloc>()
                        .add(const TransactionHistoryInit()),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  HEADER
// ─────────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header({
    required this.count,
    required this.isExporting,
    required this.hasData,
    required this.onExport,
  });

  final int count;
  final bool isExporting;
  final bool hasData;
  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const SizedBox(
              width: 40,
              height: 40,
              child: Center(
                child: Icon(FontAwesomeIcons.clockRotateLeft, size: 17, color: AppColors.accent),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Historique des transactions', style: AppTextStyles.h3),
              Text(
                '$count transaction${count > 1 ? 's' : ''}',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
          const Spacer(),
          ActionButton(
            label: isExporting ? 'Export...' : 'Excel',
            icon: FontAwesomeIcons.fileExcel,
            size: ActionButtonSize.small,
            variant: ActionButtonVariant.outlined,
            isLoading: isExporting,
            onPressed: () {
              if (!hasData || isExporting) return;
              onExport();
            },
          ),
          const SizedBox(width: AppSpacing.sm),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close, size: 18),
            tooltip: 'Fermer',
            style: IconButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
              backgroundColor: AppColors.bgElevated,
              padding: const EdgeInsets.all(AppSpacing.sm),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  KPI BAR
// ─────────────────────────────────────────────

class _KpiBar extends StatelessWidget {
  const _KpiBar({required this.bloc, required this.isLoading});
  final TransactionHistoryBloc bloc;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
      child: Row(
        children: [
          _KpiTile(
            label: 'Total net',
            value: isLoading ? '—' : Convert.intToCurrency(bloc.totalRevenue),
            color: AppColors.accent,
            icon: FontAwesomeIcons.sackDollar,
          ),
          const SizedBox(width: AppSpacing.md),
          _KpiTile(
            label: 'Total payé',
            value: isLoading ? '—' : Convert.intToCurrency(bloc.totalPaid),
            color: AppColors.success,
            icon: FontAwesomeIcons.circleCheck,
          ),
          const SizedBox(width: AppSpacing.md),
          _KpiTile(
            label: 'Total restant',
            value: isLoading ? '—' : Convert.intToCurrency(bloc.totalRemaining),
            color: bloc.totalRemaining > 0 ? AppColors.warning : AppColors.textMuted,
            icon: FontAwesomeIcons.hourglass,
          ),
        ],
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: SizedBox(
                  width: 34,
                  height: 34,
                  child: Center(child: Icon(icon, size: 14, color: color)),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTextStyles.label),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: AppTextStyles.amount.copyWith(color: color, fontSize: 15),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
