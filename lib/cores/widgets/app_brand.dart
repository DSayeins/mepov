import 'package:flutter/material.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.accent, AppColors.gradientSecondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: AppColors.accentGlow, blurRadius: 24, offset: const Offset(0, 8))],
      ),
      alignment: Alignment.center,
      child: const Text(
        AppTexts.appInitial,
        style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -1),
      ),
    );
  }
}

class AppTitle extends StatelessWidget {
  const AppTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          AppTexts.appName,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: 5,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(AppTexts.appSubtitle, style: AppTextStyles.caption),
      ],
    );
  }
}
