import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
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
      builder: (context, state) {
        if (state is LogLoading || state is LogInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is LogFailure) {
          return Center(child: Text(state.message, style: AppTextStyles.body));
        }
        if (state is LogLoaded) {
          if (state.logs.isEmpty) {
            return _buildEmpty();
          }
          return _buildTable(state.logs);
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.history_rounded, size: 48, color: AppColors.textSecondary.withValues(alpha: 0.4)),
          const SizedBox(height: AppSpacing.md),
          Text(AppTexts.logEmpty, style: AppTextStyles.body),
          const SizedBox(height: 4),
          Text(AppTexts.logEmptySubtitle, style: AppTextStyles.caption),
        ],
      ),
    );
  }

  Widget _buildTable(List<ActivityLog> logs) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(
          children: [
            _buildTableHeader(),
            const Divider(height: 1, color: AppColors.border),
            Expanded(
              child: ListView.separated(
                itemCount: logs.length,
                separatorBuilder: (context, i) => const Divider(height: 1, color: AppColors.border),
                itemBuilder: (context, index) => _LogRow(log: logs[index]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      height: 40,
      color: AppColors.bgElevated,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        children: [
          const SizedBox(width: 32),
          Expanded(
            flex: 3,
            child: Text(AppTexts.logColAction, style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600)),
          ),
          Expanded(
            flex: 2,
            child: Text(AppTexts.logColUser, style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600)),
          ),
          Expanded(
            flex: 3,
            child: Text(AppTexts.logColDetails, style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600)),
          ),
          SizedBox(
            width: 140,
            child: Text(AppTexts.logColDate, style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _LogRow extends StatelessWidget {
  const _LogRow({required this.log});

  final ActivityLog log;

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');

    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Icon(_actionIcon(log.action), size: 15, color: _actionColor(log.action)),
          ),
          Expanded(
            flex: 3,
            child: Text(
              log.action.label,
              style: AppTextStyles.body.copyWith(fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              log.username ?? '—',
              style: AppTextStyles.body.copyWith(fontSize: 13, color: AppColors.textSecondary),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              log.details ?? '—',
              style: AppTextStyles.caption,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(
            width: 140,
            child: Text(
              fmt.format(log.createdAt),
              style: AppTextStyles.caption,
            ),
          ),
        ],
      ),
    );
  }

  IconData _actionIcon(ActivityAction action) => switch (action) {
    ActivityAction.login          => Icons.login_rounded,
    ActivityAction.logout         => Icons.logout_rounded,
    ActivityAction.saleCreated    => Icons.point_of_sale_outlined,
    ActivityAction.paymentCreated => Icons.payments_outlined,
    ActivityAction.productCreated => Icons.add_box_outlined,
    ActivityAction.productUpdated => Icons.edit_outlined,
    ActivityAction.productDeleted => Icons.delete_outline_rounded,
    ActivityAction.userCreated    => Icons.person_add_outlined,
    ActivityAction.userUpdated    => Icons.manage_accounts_outlined,
    ActivityAction.userDeleted    => Icons.person_remove_outlined,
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
    ActivityAction.unknown          => Icons.help_outline_rounded,
  };

  Color _actionColor(ActivityAction action) => switch (action) {
    ActivityAction.login          => AppColors.success,
    ActivityAction.logout         => AppColors.textSecondary,
    ActivityAction.saleCreated    => AppColors.accent,
    ActivityAction.paymentCreated => AppColors.success,
    ActivityAction.productCreated => AppColors.accent,
    ActivityAction.productUpdated => AppColors.warning,
    ActivityAction.productDeleted => AppColors.danger,
    ActivityAction.userCreated    => AppColors.accent,
    ActivityAction.userUpdated    => AppColors.warning,
    ActivityAction.userDeleted    => AppColors.danger,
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
    ActivityAction.unknown          => AppColors.textMuted,
  };
}
