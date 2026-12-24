import 'package:flutter/material.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';

/// Échec de chargement affiché à la place d'une liste, avec « Réessayer » si [onRetry] est renseigné.
class AppErrorState extends StatelessWidget {
  const AppErrorState({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final retry = onRetry;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline_rounded, size: 32, color: AppColors.danger),
          const SizedBox(height: AppSpacing.md),
          // Annoncé par le lecteur d'écran dès son apparition.
          Semantics(
            liveRegion: true,
            child: Text(message, style: AppTextStyles.body, textAlign: TextAlign.center),
          ),
          if (retry != null) ...[
            const SizedBox(height: AppSpacing.lg),
            FilledButton(onPressed: retry, child: const Text(AppTexts.retry)),
          ],
        ],
      ),
    );
  }
}

/// Variante d'une ligne, sous un champ de choix dont les valeurs n'ont pas pu être chargées.
class AppFieldLoadError extends StatelessWidget {
  const AppFieldLoadError({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(message, style: AppTextStyles.captionMedium.copyWith(color: AppColors.danger)),
          ),
        ),
        TextButton(onPressed: onRetry, child: const Text(AppTexts.retry)),
      ],
    );
  }
}
