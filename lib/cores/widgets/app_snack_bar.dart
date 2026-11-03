import 'package:flutter/material.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';

enum SnackBarType { success, error, warning, info }

extension AppSnackBar on BuildContext {
  void showSnackBar(String message, {SnackBarType type = SnackBarType.info}) {
    final color = _colorFor(type);
    // Fond blanc, bordure de la couleur du type et ombre : se détache du fond de page (#F8FAFC), ce que
    // l'ancien fond bgElevated (#F1F5F9) ne faisait presque pas.
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(_iconFor(type), color: color, size: 18),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(message, style: AppTextStyles.bodySm.copyWith(color: AppColors.textPrimary))),
          ],
        ),
        backgroundColor: AppColors.bgSurface,
        elevation: 6,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: color, width: 1.5),
        ),
        margin: const EdgeInsets.all(AppSpacing.lg),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  IconData _iconFor(SnackBarType type) => switch (type) {
    SnackBarType.success => Icons.check_circle_outline_rounded,
    SnackBarType.error   => Icons.error_outline_rounded,
    SnackBarType.warning => Icons.warning_amber_rounded,
    SnackBarType.info    => Icons.info_outline_rounded,
  };

  Color _colorFor(SnackBarType type) => switch (type) {
    SnackBarType.success => AppColors.success,
    SnackBarType.error   => AppColors.danger,
    SnackBarType.warning => AppColors.warning,
    SnackBarType.info    => AppColors.info,
  };
}
