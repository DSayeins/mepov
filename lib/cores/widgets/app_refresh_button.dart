import 'package:flutter/material.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/widgets/app_pressable.dart';

class AppRefreshButton extends StatelessWidget {
  const AppRefreshButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Nom porté par le bouton : l'info-bulle le mettrait sur un élément à part.
    return Tooltip(
      message: AppTexts.refresh,
      excludeFromSemantics: true,
      child: AppPressable(
        label: AppTexts.refresh,
        onTap: onTap,
        builder: (focused) => Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.bgElevated,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: focused ? AppColors.accent : AppColors.border),
          ),
          child: const Icon(Icons.refresh_rounded, size: 16, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}
