import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/server.dart';
import 'package:mepov/cores/router/app_routes.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/features/server/presentation/bloc/server_bloc.dart';

part 'server_list_item.dart';
part 'server_add_dialog.dart';

class ServerScreen extends StatelessWidget {
  const ServerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => sl<ServerBloc>()..add(const LoadServersRequested()), child: const _ServerView());
  }
}

class _ServerView extends StatelessWidget {
  const _ServerView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ServerBloc, ServerState>(
      listener: (context, state) {
        if (state is ServerFailure) context.showSnackBar(state.message, type: SnackBarType.error);
      },
      child: Scaffold(
        body: Row(
          children: [
            // ── Panel gauche sombre ──────────────────────
            Expanded(flex: 4, child: _SetupPanel()),

            // ── Panel droit actions ──────────────────────
            Expanded(flex: 5, child: _ActionPanel()),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  SETUP PANEL (gauche — sombre)
// ─────────────────────────────────────────────

class _SetupPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF080C12),
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _DotGridPainter())),
          Padding(
            padding: const EdgeInsets.all(48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLogo(),
                const Spacer(flex: 2),
                _buildHeadline(),
                const Spacer(flex: 3),
                _buildSteps(),
                const SizedBox(height: AppSpacing.xxl),
                _buildFooter(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.accent, AppColors.gradientSecondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          alignment: Alignment.center,
          child: const Text(
            'M',
            style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          AppTexts.appName.toUpperCase(),
          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 3),
        ),
      ],
    );
  }

  Widget _buildHeadline() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(width: 32, height: 2, color: AppColors.accent),
        const SizedBox(height: AppSpacing.xl),
        Text(
          'Configuration\ndu serveur.',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 40,
            fontWeight: FontWeight.w700,
            height: 1.1,
            letterSpacing: -1.5,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          AppTexts.serverSubtitle,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 13, height: 1.6),
        ),
      ],
    );
  }

  Widget _buildSteps() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StepItem(number: '01', text: AppTexts.serverAdd),
        const SizedBox(height: AppSpacing.lg),
        _StepItem(number: '02', text: AppTexts.serverActivate),
        const SizedBox(height: AppSpacing.lg),
        _StepItem(number: '03', text: AppTexts.serverContinue),
      ],
    );
  }

  Widget _buildFooter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(width: double.infinity, height: 0.5, color: Colors.white.withValues(alpha: 0.1)),
        const SizedBox(height: AppSpacing.md),
        Text(AppTexts.copyright, style: TextStyle(color: Colors.white.withValues(alpha: 0.2), fontSize: 11)),
      ],
    );
  }
}

class _StepItem extends StatelessWidget {
  const _StepItem({required this.number, required this.text});

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          number,
          style: const TextStyle(
            color: AppColors.accent,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Container(width: 20, height: 0.5, color: Colors.white24),
        const SizedBox(width: AppSpacing.md),
        Text(text, style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 13)),
      ],
    );
  }
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.04);
    const spacing = 36.0;
    for (double x = spacing; x < size.width; x += spacing) {
      for (double y = spacing; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 0.8, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────
//  ACTION PANEL (droite — clair)
// ─────────────────────────────────────────────

class _ActionPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bgBase,
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppTexts.serverTitle, style: AppTextStyles.h2),
            const SizedBox(height: AppSpacing.sm),
            Text(AppTexts.serverSubtitle, style: AppTextStyles.bodySm),
            const SizedBox(height: AppSpacing.h1),
            const Expanded(child: _ServerList()),
            const SizedBox(height: AppSpacing.lg),
            _BottomActions(),
          ],
        ),
      ),
    );
  }
}

class _ServerList extends StatelessWidget {
  const _ServerList();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ServerBloc, ServerState>(
      builder: (context, state) {
        if (state is ServerLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is ServerLoaded && state.servers.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.bgElevated,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.dns_outlined, size: 24, color: AppColors.textMuted),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(AppTexts.serverEmpty, style: AppTextStyles.h3),
                const SizedBox(height: AppSpacing.sm),
                Text(AppTexts.serverEmptySubtitle, style: AppTextStyles.bodySm),
              ],
            ),
          );
        }
        if (state is ServerLoaded) {
          return ListView.separated(
            itemCount: state.servers.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, index) => _ServerListItem(server: state.servers[index]),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class _BottomActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _ServerAddDialog.show(context),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text(AppTexts.serverAdd),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: FilledButton(
            onPressed: () => context.go(AppRoutes.launch),
            child: const Text(AppTexts.serverContinue),
          ),
        ),
      ],
    );
  }
}
