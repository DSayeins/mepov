import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/services/backup_config.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_form_layout.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/features/backup/view/bloc/backup_bloc.dart';

// ─────────────────────────────────────────────
//  BACKUP DIALOG
//  Permet de configurer le dossier de destination
//  et de déclencher une sauvegarde manuelle.
// ─────────────────────────────────────────────

class BackupDialog extends StatefulWidget {
  const BackupDialog({super.key});

  @override
  State<BackupDialog> createState() => _BackupDialogState();
}

class _BackupDialogState extends State<BackupDialog> with NotificationMixin<BackupDialog> {
  @override
  void initState() {
    super.initState();
    context.read<BackupBloc>().add(const BackupInit());
  }

  Future<void> _pickFolder() async {
    final result = await FilePicker.platform.getDirectoryPath(
      dialogTitle: 'Choisir le dossier de sauvegarde',
    );
    if (result != null && mounted) {
      context.read<BackupBloc>().add(BackupSetFolder(result));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BackupBloc, BackupState>(
      listener: (context, state) {
        if (state is BackupSuccess) {
          showSuccess('Sauvegarde créée avec succès');
        } else if (state is BackupError) {
          showError(state.message);
        }
      },
      builder: (context, state) {
        final config = state.config;
        final isRunning = state is BackupRunning;
        final hasFolder = config.folderPath != null && config.folderPath!.isNotEmpty;

        return BaseFormLayout(
          title: 'Sauvegarde automatique',
          subtitle: 'Export SQL compressé de la base de données',
          icon: FontAwesomeIcons.database,
          gradientColors: const [Color(0xFF6366F1), Color(0xFF4338CA)],
          width: 520,
          actions: [
            FormActionButton(
              label: isRunning ? 'Sauvegarde en cours...' : 'Sauvegarder maintenant',
              icon: FontAwesomeIcons.floppyDisk,
              isLoading: isRunning,
              onPressed: hasFolder && !isRunning ? () => context.read<BackupBloc>().add(const BackupRun()) : () {},
              variant: hasFolder ? ActionButtonVariant.primary : ActionButtonVariant.outlined,
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Statut ──────────────────────────────────
              _StatusCard(config: config),
              const SizedBox(height: AppSpacing.lg),

              // ── Sélection du dossier ─────────────────────
              const Text(
                'DOSSIER DE DESTINATION',
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _FolderRow(
                folderPath: config.folderPath,
                onPick: _pickFolder,
              ),
              const SizedBox(height: AppSpacing.lg),

              // ── Info format ──────────────────────────────
              _InfoBox(
                icon: FontAwesomeIcons.circleInfo,
                text:
                    'La sauvegarde génère un fichier ZIP contenant un dump SQL complet de la base de données. '
                    'Elle est déclenchée automatiquement au démarrage si la dernière sauvegarde remonte à plus de 24 heures.',
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  STATUS CARD
// ─────────────────────────────────────────────

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.config});
  final BackupConfig config;

  @override
  Widget build(BuildContext context) {
    final hasFolder = config.folderPath != null && config.folderPath!.isNotEmpty;
    final lastBackup = config.lastBackupAt;

    final String statusLabel;
    final Color statusColor;
    final IconData statusIcon;

    if (!hasFolder) {
      statusLabel = 'Non configurée';
      statusColor = AppColors.textMuted;
      statusIcon = FontAwesomeIcons.circleXmark;
    } else if (lastBackup == null) {
      statusLabel = 'Jamais effectuée';
      statusColor = AppColors.warning;
      statusIcon = FontAwesomeIcons.triangleExclamation;
    } else {
      final diff = DateTime.now().difference(lastBackup);
      if (diff.inHours < 24) {
        statusLabel = 'Dernière sauvegarde il y a ${diff.inHours}h';
        statusColor = AppColors.success;
        statusIcon = FontAwesomeIcons.circleCheck;
      } else {
        statusLabel = 'Dernière sauvegarde ${DateFormat('dd/MM/yyyy').format(lastBackup)}';
        statusColor = AppColors.warning;
        statusIcon = FontAwesomeIcons.triangleExclamation;
      }
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: statusColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(statusIcon, size: 16, color: statusColor),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('État de la sauvegarde', style: AppTextStyles.label),
                const SizedBox(height: 2),
                Text(statusLabel, style: AppTextStyles.body.copyWith(color: statusColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  FOLDER ROW
// ─────────────────────────────────────────────

class _FolderRow extends StatelessWidget {
  const _FolderRow({required this.folderPath, required this.onPick});
  final String? folderPath;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final hasFolder = folderPath != null && folderPath!.isNotEmpty;

    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
            decoration: BoxDecoration(
              color: AppColors.bgElevated,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Icon(
                  FontAwesomeIcons.folderOpen,
                  size: 13,
                  color: hasFolder ? AppColors.warning : AppColors.textMuted,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    hasFolder ? folderPath! : 'Aucun dossier sélectionné',
                    style: AppTextStyles.body.copyWith(
                      color: hasFolder ? AppColors.textPrimary : AppColors.textMuted,
                      fontFamily: hasFolder ? 'JetBrainsMono' : 'Sora',
                      fontSize: hasFolder ? 12 : 13,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        ActionButton(
          label: 'Parcourir',
          icon: FontAwesomeIcons.folder,
          size: ActionButtonSize.small,
          variant: ActionButtonVariant.outlined,
          onPressed: onPick,
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  INFO BOX
// ─────────────────────────────────────────────

class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.infoSoft,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.info.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 13, color: AppColors.info),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(text, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
          ),
        ],
      ),
    );
  }
}
