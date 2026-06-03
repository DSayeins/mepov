import 'package:flutter/material.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';

enum SnackBarType { success, error, warning, info }

extension AppSnackBar on BuildContext {
  void showSnackBar(String message, {SnackBarType type = SnackBarType.info}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(_iconFor(type), color: _colorFor(type), size: 18),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(message, style: AppTextStyles.bodySm.copyWith(color: AppColors.textPrimary))),
          ],
        ),
        backgroundColor: AppColors.bgElevated,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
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
