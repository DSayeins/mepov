import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/server.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/cores/router/app_routes.dart';
import 'package:uuid/uuid.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/features/backup/presentation/views/backup_restore_link.dart';
import 'package:mepov/features/first_setup/presentation/bloc/first_setup_bloc.dart';

part 'first_setup_user_form.dart';
part 'first_setup_server_form.dart';
part 'first_setup_shop_form.dart';

class FirstSetupScreen extends StatelessWidget {
  const FirstSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => sl<FirstSetupBloc>(), child: const _FirstSetupView());
  }
}

class _FirstSetupView extends StatefulWidget {
  const _FirstSetupView();

  @override
  State<_FirstSetupView> createState() => _FirstSetupViewState();
}

class _FirstSetupViewState extends State<_FirstSetupView> {
  int _step = 1;

  @override
  Widget build(BuildContext context) {
    return BlocListener<FirstSetupBloc, FirstSetupState>(
      listener: (context, state) {
        if (state is FirstSetupUserCreated) setState(() => _step = 2);
        if (state is FirstSetupServerCreated) setState(() => _step = 3);
        if (state is FirstSetupComplete) context.go(AppRoutes.launch);
        if (state is FirstSetupFailure) context.showSnackBar(state.message, type: SnackBarType.error);
      },
      child: Scaffold(
        body: Row(
          children: [
            Expanded(flex: 6, child: _LeftPanel(step: _step)),
            Expanded(flex: 3, child: _RightPanel(step: _step)),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  PANEL GAUCHE — sombre
// ─────────────────────────────────────────────

class _LeftPanel extends StatelessWidget {
  const _LeftPanel({required this.step});

  final int step;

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
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Column(
        key: ValueKey(step),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 32, height: 2, color: AppColors.accent),
          const SizedBox(height: AppSpacing.xl),
          Text(
            step == 1 ? AppTexts.firstSetupStep1Title : step == 2 ? AppTexts.firstSetupStep2Title : AppTexts.firstSetupStep3Title,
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
            step == 1 ? AppTexts.firstSetupStep1Subtitle : step == 2 ? AppTexts.firstSetupStep2Subtitle : AppTexts.firstSetupStep3Subtitle,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 13, height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _buildSteps() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StepItem(number: '01', text: AppTexts.firstSetupStep1Label, active: step == 1, done: step > 1),
        const SizedBox(height: AppSpacing.lg),
        _StepItem(number: '02', text: AppTexts.firstSetupStep2Label, active: step == 2, done: step > 2),
        const SizedBox(height: AppSpacing.lg),
        _StepItem(number: '03', text: AppTexts.firstSetupStep3Label, active: step == 3, done: false),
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
  const _StepItem({required this.number, required this.text, required this.active, required this.done});

  final String number;
  final String text;
  final bool active;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final color = done
        ? AppColors.accent
        : active
        ? Colors.white
        : Colors.white.withValues(alpha: 0.3);

    return Row(
      children: [
        done
            ? const Icon(Icons.check_rounded, size: 14, color: AppColors.accent)
            : Text(
                number,
                style: TextStyle(
                  color: active ? AppColors.accent : Colors.white.withValues(alpha: 0.3),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
        const SizedBox(width: AppSpacing.md),
        Container(width: 20, height: 0.5, color: Colors.white24),
        const SizedBox(width: AppSpacing.md),
        Text(text, style: TextStyle(color: color, fontSize: 13)),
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
//  PANEL DROIT — formulaires
// ─────────────────────────────────────────────

class _RightPanel extends StatelessWidget {
  const _RightPanel({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bgBase,
      padding: const EdgeInsets.all(48),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: switch (step) {
          1 => const _UserForm(key: ValueKey('user')),
          2 => const _ServerForm(key: ValueKey('server')),
          _ => const _ShopForm(key: ValueKey('shop')),
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CHAMP DE FORMULAIRE PARTAGÉ
// ─────────────────────────────────────────────

class _SetupField extends StatelessWidget {
  const _SetupField({
    required this.controller,
    required this.label,
    required this.hint,
    this.obscureText = false,
    this.validator,
  }) : keyboardType = TextInputType.text, maxLength = null, inputFormatters = null;

  final TextEditingController controller;
  final String label;
  final String hint;
  final bool obscureText;
  final TextInputType keyboardType;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: AppSpacing.sm),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          maxLength: maxLength,
          inputFormatters: inputFormatters,
          style: AppTextStyles.input,
          decoration: InputDecoration(hintText: hint, hintStyle: AppTextStyles.inputHint, counterText: ''),
          validator: validator,
        ),
      ],
    );
  }
}
