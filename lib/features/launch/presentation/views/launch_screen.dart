import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/router/app_routes.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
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
        if (state is LaunchNoServer) context.go(AppRoutes.serverConfig);
        if (state is LaunchAuthenticated) context.go(AppRoutes.home);
        if (state is LaunchUnauthenticated) context.go(AppRoutes.login);
      },
      child: Scaffold(
        backgroundColor: AppColors.bgBase,
        body: BlocBuilder<LaunchBloc, LaunchState>(
          builder: (context, state) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _Logo(),
                  const SizedBox(height: AppSpacing.xxl),
                  _AppName(),
                  const SizedBox(height: AppSpacing.xxl),
                  if (state is LaunchFailure) ...[_ErrorSection(message: state.message)] else ...[_LoadingSection()],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.accent, Color(0xFF2E5C9A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: const Color(0x664F8EF7), blurRadius: 40, offset: const Offset(0, 15))],
      ),
      alignment: Alignment.center,
      child: const Text(
        'M',
        style: TextStyle(color: Colors.white, fontSize: 56, fontWeight: FontWeight.w700, letterSpacing: -2),
      ),
    );
  }
}

class _AppName extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('Mepov', style: AppTextStyles.display.copyWith(fontSize: 36, letterSpacing: -1)),
        const SizedBox(height: AppSpacing.sm),
        Text('Point de vente intelligent', style: AppTextStyles.body.copyWith(color: AppColors.textSecondary)),
      ],
    );
  }
}

class _LoadingSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: Column(
        children: [
          LinearProgressIndicator(
            backgroundColor: AppColors.bgElevated,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text('Chargement en cours...', style: AppTextStyles.caption),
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
        const Icon(Icons.error_outline_rounded, color: AppColors.danger, size: 32),
        const SizedBox(height: AppSpacing.md),
        Text(message, style: AppTextStyles.bodySm, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.lg),
        OutlinedButton(
          onPressed: () => context.read<LaunchBloc>().add(const LaunchInitEvent()),
          child: const Text('Réessayer', style: AppTextStyles.label),
        ),
      ],
    );
  }
}
