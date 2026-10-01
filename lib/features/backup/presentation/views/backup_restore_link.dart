import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/features/backup/presentation/bloc/backup_bloc.dart';
import 'package:mepov/features/backup/presentation/views/backup_restore_listener.dart';

/// Lien « Restaurer une sauvegarde existante », utilisable hors de l'écran Sauvegarde.
class BackupRestoreLink extends StatelessWidget {
  const BackupRestoreLink({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BackupBloc>(),
      child: BackupRestoreListener(
        child: BlocBuilder<BackupBloc, BackupState>(
          builder: (context, state) => Center(
            child: TextButton.icon(
              onPressed: state is BackupProcessing
                  ? null
                  : () => context.read<BackupBloc>().add(const RestoreRequested()),
              icon: const Icon(Icons.restore_rounded, size: 16),
              label: const Text(AppTexts.firstSetupRestoreLink),
            ),
          ),
        ),
      ),
    );
  }
}
