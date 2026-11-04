import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/router/app_routes.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_brand.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/features/launch/presentation/bloc/launch_bloc.dart';

class LaunchScreen extends StatelessWidget {
  const LaunchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => sl<LaunchBloc>()..add(const LaunchInitEvent()), child: const _LaunchView());
  }
}

class _LaunchView extends StatelessWidget {
  const _LaunchView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<LaunchBloc, LaunchState>(
      listener: (context, state) {
        // Le message reste affiché après la navigation (ScaffoldMessenger racine).
        if (LocalDatabaseService.consumeRestoreFailure()) {
          context.showSnackBar(AppTexts.backupRestoreFailed, type: SnackBarType.error);
        }
        if (state is LaunchFirstConfig) context.go(AppRoutes.firstSetup);
        if (state is LaunchAuthenticated) context.go(AppRoutes.home);
        if (state is LaunchUnauthenticated) context.go(AppRoutes.auth);
      },
      child: Scaffold(
        backgroundColor: AppColors.bgSurface,
        body: Stack(
          children: [
            // ── Fond : grand M incliné ───────────────────────────
            Positioned(
              right: -80,
              bottom: -120,
              child: Transform.rotate(
                angle: -pi / 18,
                child: Text(
                  AppTexts.appInitial,
                  // Filigrane décoratif : taille propre à ce seul usage.
                  style: AppTextStyles.display.copyWith(
                    fontSize: 520,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary.withValues(alpha: 0.03),
                    height: 1,
                    letterSpacing: -30,
                  ),
                ),
              ),
            ),

            // ── Contenu centré ───────────────────────────────────
            Center(
              child: BlocBuilder<LaunchBloc, LaunchState>(
                builder: (context, state) {
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const AppLogo(),
                      const SizedBox(height: AppSpacing.xxl),
                      const AppTitle(),
                      const SizedBox(height: AppSpacing.h1),
                      if (state is LaunchFailure) _ErrorSection(message: state.message) else _LoadingSection(),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: Column(
        children: [
          LinearProgressIndicator(
            backgroundColor: AppColors.bgElevated,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
            borderRadius: BorderRadius.circular(AppRadius.xs),
            minHeight: 2,
          ),
        ],
      ),
    );
  }
}

class _ErrorSection extends StatelessWidget {
  const _ErrorSection({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(color: AppColors.dangerSoft, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: const Icon(Icons.error_outline_rounded, size: 18, color: AppColors.danger),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(message, style: AppTextStyles.bodySm, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.lg),
        TextButton(
          onPressed: () => context.read<LaunchBloc>().add(const LaunchInitEvent()),
          child: Text(
            AppTexts.retry,
            style: AppTextStyles.captionMedium.copyWith(fontWeight: FontWeight.w600, letterSpacing: 0.5),
          ),
        ),
      ],
    );
  }
}
