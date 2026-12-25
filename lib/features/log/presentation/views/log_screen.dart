import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_table.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/domain/models/activity_log.dart';
import 'package:mepov/features/log/presentation/bloc/log_bloc.dart';

class LogScreen extends StatelessWidget {
  const LogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Contrôle avant tout chargement : la barre latérale masque l'entrée, mais la route reste accessible.
    if (!sl<UserService>().isAdmin) {
      return Center(child: Text(AppTexts.errorUnauthorized, style: AppTextStyles.bodySm));
    }
    return BlocProvider(
      create: (_) => sl<LogBloc>()..add(const LoadLogsRequested()),
      child: const _LogView(),
    );
  }
}

class _LogView extends StatelessWidget {
  const _LogView();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: AppSpacing.xl),
          const Expanded(child: _LogContent()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppTexts.logTitle, style: AppTextStyles.h2),
        const SizedBox(height: 2),
        Text(AppTexts.logSubtitle, style: AppTextStyles.bodySm),
      ],
    );
  }
}

class _LogContent extends StatelessWidget {
  const _LogContent();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LogBloc, LogState>(
      builder: (context, state) => switch (state) {
        LogFailure(:final message) => _buildTable(
          const [],
          error: message,
          onRetry: () => context.read<LogBloc>().add(const LoadLogsRequested()),
        ),
        LogLoaded(:final logs) => _buildTable(logs),
        LogInitial() || LogLoading() => _buildTable(const [], isLoading: true),
      },
    );
  }

  Widget _buildTable(List<ActivityLog> logs, {bool isLoading = false, String? error, VoidCallback? onRetry}) {
    return AppTable<ActivityLog>(
      columns: _logColumns,
      items: logs,
      isLoading: isLoading,
      error: error,
      onRetry: onRetry,
      rowHeight: 44,
      emptyIcon: Icons.history_rounded,
      emptyTitle: AppTexts.logEmpty,
      emptySubtitle: AppTexts.logEmptySubtitle,
    );
  }
}

// ─────────────────────────────────────────────
//  COLONNES
// ─────────────────────────────────────────────

final _logColumns = <AppTableColumn<ActivityLog>>[
  AppTableColumn(
    label: AppTexts.logColAction,
    flex: 3,
    cellBuilder: (log) => Row(
      children: [
        Icon(_actionIcon(log.action), size: 15, color: _actionColor(log.action)),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: Text(log.action.label, style: AppTextStyles.body, overflow: TextOverflow.ellipsis)),
      ],
    ),
  ),
  AppTableColumn(
    label: AppTexts.logColUser,
    width: const AppColumnWidth.intrinsic(max: 180),
    cellBuilder: (log) => Text(
      log.username ?? '—',
      style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
      overflow: TextOverflow.ellipsis,
    ),
  ),
  AppTableColumn(
    label: AppTexts.logColDetails,
    flex: 3,
    cellBuilder: (log) => Text(log.details ?? '—', style: AppTextStyles.caption, overflow: TextOverflow.ellipsis),
  ),
  AppTableColumn(
    label: AppTexts.logColDate,
    width: const AppColumnWidth.intrinsic(),
    cellBuilder: (log) => Text(Convert.dateTimeToDisplay(log.createdAt), style: AppTextStyles.caption),
  ),
];

IconData _actionIcon(ActivityAction action) => switch (action) {
  ActivityAction.login            => Icons.login_rounded,
  ActivityAction.logout           => Icons.logout_rounded,
  ActivityAction.saleCreated      => Icons.point_of_sale_outlined,
  ActivityAction.paymentCreated   => Icons.payments_outlined,
  ActivityAction.productCreated   => Icons.add_box_outlined,
  ActivityAction.productUpdated   => Icons.edit_outlined,
  ActivityAction.productDeleted   => Icons.delete_outline_rounded,
  ActivityAction.userCreated      => Icons.person_add_outlined,
  ActivityAction.userUpdated      => Icons.manage_accounts_outlined,
  ActivityAction.userDeleted      => Icons.person_remove_outlined,
  ActivityAction.backupCreated    => Icons.save_alt_rounded,
  ActivityAction.backupRestored   => Icons.settings_backup_restore_rounded,
  ActivityAction.refundCreated    => Icons.undo_rounded,
  ActivityAction.expenseCreated   => Icons.receipt_long_outlined,
  ActivityAction.expenseUpdated   => Icons.edit_outlined,
  ActivityAction.expenseDeleted   => Icons.delete_outline_rounded,
  ActivityAction.clientCreated    => Icons.person_add_outlined,
  ActivityAction.clientUpdated    => Icons.manage_accounts_outlined,
  ActivityAction.clientDeleted    => Icons.person_remove_outlined,
  ActivityAction.movementCreated  => Icons.swap_vert_rounded,
  ActivityAction.movementUpdated  => Icons.edit_outlined,
  ActivityAction.transferSent     => Icons.local_shipping_outlined,
  ActivityAction.promotionCreated => Icons.local_offer_outlined,
  ActivityAction.promotionDeleted => Icons.delete_outline_rounded,
  ActivityAction.expenseCategoryCreated => Icons.category_outlined,
  ActivityAction.expenseCategoryUpdated => Icons.edit_outlined,
  ActivityAction.expenseCategoryDeleted => Icons.delete_outline_rounded,
  ActivityAction.recipientCreated       => Icons.person_add_outlined,
  ActivityAction.recipientDeleted       => Icons.person_remove_outlined,
  ActivityAction.serverAdded            => Icons.dns_outlined,
  ActivityAction.serverUpdated          => Icons.edit_outlined,
  ActivityAction.serverActivated        => Icons.check_circle_outline_rounded,
  ActivityAction.serverDeleted          => Icons.delete_outline_rounded,
  ActivityAction.firstSetupCompleted    => Icons.rocket_launch_outlined,
  ActivityAction.cashierClosed          => Icons.lock_outline_rounded,
  ActivityAction.cashierCounted         => Icons.calculate_outlined,
  ActivityAction.unknown          => Icons.help_outline_rounded,
};

Color _actionColor(ActivityAction action) => switch (action) {
  ActivityAction.login            => AppColors.success,
  ActivityAction.logout           => AppColors.textSecondary,
  ActivityAction.saleCreated      => AppColors.accent,
  ActivityAction.paymentCreated   => AppColors.success,
  ActivityAction.productCreated   => AppColors.accent,
  ActivityAction.productUpdated   => AppColors.warning,
  ActivityAction.productDeleted   => AppColors.danger,
  ActivityAction.userCreated      => AppColors.accent,
  ActivityAction.userUpdated      => AppColors.warning,
  ActivityAction.userDeleted      => AppColors.danger,
  ActivityAction.backupCreated    => AppColors.success,
  ActivityAction.backupRestored   => AppColors.warning,
  ActivityAction.refundCreated    => AppColors.danger,
  ActivityAction.expenseCreated   => AppColors.accent,
  ActivityAction.expenseUpdated   => AppColors.warning,
  ActivityAction.expenseDeleted   => AppColors.danger,
  ActivityAction.clientCreated    => AppColors.accent,
  ActivityAction.clientUpdated    => AppColors.warning,
  ActivityAction.clientDeleted    => AppColors.danger,
  ActivityAction.movementCreated  => AppColors.accent,
  ActivityAction.movementUpdated  => AppColors.warning,
  ActivityAction.transferSent     => AppColors.accent,
  ActivityAction.promotionCreated => AppColors.accent,
  ActivityAction.promotionDeleted => AppColors.danger,
  ActivityAction.expenseCategoryCreated => AppColors.accent,
  ActivityAction.expenseCategoryUpdated => AppColors.warning,
  ActivityAction.expenseCategoryDeleted => AppColors.danger,
  ActivityAction.recipientCreated       => AppColors.accent,
  ActivityAction.recipientDeleted       => AppColors.danger,
  ActivityAction.serverAdded            => AppColors.accent,
  ActivityAction.serverUpdated          => AppColors.warning,
  ActivityAction.serverActivated        => AppColors.success,
  ActivityAction.serverDeleted          => AppColors.danger,
  ActivityAction.firstSetupCompleted    => AppColors.success,
  ActivityAction.cashierClosed          => AppColors.accent,
  ActivityAction.cashierCounted         => AppColors.warning,
  ActivityAction.unknown          => AppColors.textMuted,
};
