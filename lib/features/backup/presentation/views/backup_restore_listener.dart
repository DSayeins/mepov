import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/widgets/app_confirm_dialog.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/features/backup/data/service/app_restarter.dart';
import 'package:mepov/features/backup/presentation/bloc/backup_bloc.dart';

/// Fin du parcours de restauration : confirmation, relance de l'app, erreurs.
/// À placer sous un `BlocProvider<BackupBloc>`.
class BackupRestoreListener extends StatelessWidget {
  const BackupRestoreListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<BackupBloc, BackupState>(
      listenWhen: (_, s) => s is BackupRestoreReady || s is BackupRestoreStaged || s is BackupFailure,
      listener: (context, state) {
        switch (state) {
          case BackupRestoreReady(:final path):
            showConfirmDialog(
              context: context,
              title: AppTexts.backupRestoreConfirmTitle,
              message: AppTexts.backupRestoreConfirmMessage,
              confirmLabel: AppTexts.backupRestore,
              isDanger: true,
              onConfirm: () => context.read<BackupBloc>().add(RestoreConfirmed(path)),
            );
          case BackupRestoreStaged():
            sl<AppRestarter>().restart();
          case BackupFailure(:final message):
            context.showSnackBar(message, type: SnackBarType.error);
          default:
            break;
        }
      },
      child: child,
    );
  }
}
