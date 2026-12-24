import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_error_state.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/features/backup/domain/models/backup_file.dart';
import 'package:mepov/features/backup/presentation/bloc/backup_bloc.dart';
import 'package:mepov/features/backup/presentation/views/backup_restore_listener.dart';

class BackupScreen extends StatelessWidget {
  const BackupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BackupBloc>()..add(const LoadAutoBackupsRequested()),
      child: const BackupRestoreListener(child: _BackupView()),
    );
  }
}

class _BackupView extends StatelessWidget {
  const _BackupView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<BackupBloc, BackupState>(
      listenWhen: (_, s) => s is BackupCreated,
      listener: (context, state) => context.showSnackBar(
        '${AppTexts.backupCreatedPrefix} ${(state as BackupCreated).path}',
        type: SnackBarType.success,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Header(),
            const SizedBox(height: AppSpacing.xl),
            Text(AppTexts.backupAutoTitle, style: AppTextStyles.h3),
            const SizedBox(height: AppSpacing.md),
            const Expanded(child: _AutoBackupList()),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppTexts.backupTitle, style: AppTextStyles.h2),
              const SizedBox(height: 2),
              Text(AppTexts.backupSubtitle, style: AppTextStyles.bodySm),
            ],
          ),
        ),
        BlocBuilder<BackupBloc, BackupState>(
          builder: (context, state) {
            final busy = state is BackupProcessing;
            final bloc = context.read<BackupBloc>();
            return Row(
              children: [
                OutlinedButton.icon(
                  onPressed: busy ? null : () => bloc.add(const RestoreRequested()),
                  icon: const Icon(Icons.restore_rounded, size: 18),
                  label: const Text(AppTexts.backupRestoreFromFile),
                ),
                const SizedBox(width: AppSpacing.sm),
                FilledButton.icon(
                  onPressed: busy ? null : () => bloc.add(const CreateBackupRequested()),
                  icon: const Icon(Icons.save_alt_rounded, size: 18),
                  label: const Text(AppTexts.backupCreate),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _AutoBackupList extends StatelessWidget {
  const _AutoBackupList();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BackupBloc, BackupState>(
      buildWhen: (_, s) => s is BackupLoading || s is BackupLoaded || s is BackupLoadFailure,
      builder: (context, state) {
        if (state is BackupLoadFailure) {
          return AppErrorState(
            message: state.message,
            onRetry: () => context.read<BackupBloc>().add(const LoadAutoBackupsRequested()),
          );
        }
        if (state is! BackupLoaded) {
          return const Center(child: CircularProgressIndicator(semanticsLabel: AppTexts.loading));
        }
        if (state.backups.isEmpty) return const _EmptyList();
        return DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: AppRadius.medium,
            border: Border.all(color: AppColors.border),
          ),
          child: ClipRRect(
            borderRadius: AppRadius.medium,
            child: ListView.separated(
              itemCount: state.backups.length,
              separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.border),
              itemBuilder: (_, index) => _BackupRow(backup: state.backups[index]),
            ),
          ),
        );
      },
    );
  }
}

class _EmptyList extends StatelessWidget {
  const _EmptyList();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.backup_outlined, size: 48, color: AppColors.textSecondary.withValues(alpha: 0.4)),
          const SizedBox(height: AppSpacing.md),
          Text(AppTexts.backupAutoEmpty, style: AppTextStyles.body),
          const SizedBox(height: 4),
          Text(AppTexts.backupAutoEmptySubtitle, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

class _BackupRow extends StatelessWidget {
  const _BackupRow({required this.backup});

  final BackupFile backup;

  String get _size {
    final kb = backup.sizeBytes / 1024;
    return kb < 1024
        ? '${kb.toStringAsFixed(0)} ${AppTexts.backupSizeKb}'
        : '${(kb / 1024).toStringAsFixed(1)} ${AppTexts.backupSizeMb}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: Row(
        children: [
          const Icon(Icons.history_rounded, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(backup.createdAt),
              style: AppTextStyles.body,
            ),
          ),
          Text(_size, style: AppTextStyles.caption),
          const SizedBox(width: AppSpacing.lg),
          TextButton(
            onPressed: () => context.read<BackupBloc>().add(RestoreRequested(path: backup.path)),
            child: const Text(AppTexts.backupRestore),
          ),
        ],
      ),
    );
  }
}
