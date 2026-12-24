import 'package:flutter/material.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';

class AppRefreshButton extends StatelessWidget {
  const AppRefreshButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      // Nom porté par le bouton : l'info-bulle le mettrait sur un élément à part.
      container: true,
      button: true,
      label: AppTexts.refresh,
      child: Tooltip(
        message: AppTexts.refresh,
        excludeFromSemantics: true,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.bgElevated,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(Icons.refresh_rounded, size: 16, color: AppColors.textSecondary),
            ),
          ),
        ),
      ),
    );
  }
}
