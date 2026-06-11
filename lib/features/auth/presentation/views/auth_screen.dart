import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/router/app_routes.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_brand.dart';
import 'package:mepov/features/auth/presentation/bloc/auth_bloc.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => sl<AuthBloc>(), child: const _AuthView());
  }
}

class _AuthView extends StatefulWidget {
  const _AuthView();

  @override
  State<_AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<_AuthView> {
  static const int _pinLength = 4;
  final List<String> _digits = [];

  void _onDigit(String digit) {
    if (_digits.length >= _pinLength) return;
    setState(() => _digits.add(digit));
    if (_digits.length == _pinLength) {
      context.read<AuthBloc>().add(AuthPinSubmitted(_digits.join()));
    }
  }

  void _onDelete() {
    if (_digits.isEmpty) return;
    setState(() => _digits.removeLast());
  }

  void _reset() => setState(() => _digits.clear());

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          sl<UserService>().set(state.user.name, state.user.role);
          context.go(AppRoutes.launch);
        }
        if (state is AuthFailure) {
          _reset();
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: AppColors.danger));
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bgSurface,
        body: Center(
          child: SizedBox(
            width: 320,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const AppLogo(),
                const SizedBox(height: AppSpacing.xxl),
                const AppTitle(),
                const SizedBox(height: AppSpacing.h1),
                Text(AppTexts.pinTitle, style: AppTextStyles.bodyMedium),
                const SizedBox(height: AppSpacing.xxl),
                _PinDots(filled: _digits.length, total: _pinLength),
                const SizedBox(height: AppSpacing.h1),
                _PinPad(onDigit: _onDigit, onDelete: _onDelete),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Indicateurs de saisie ───────────────────────────────────────────────────

class _PinDots extends StatelessWidget {
  const _PinDots({required this.filled, required this.total});

  final int filled;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (i) {
        final active = i < filled;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? AppColors.accent : Colors.transparent,
            border: Border.all(color: active ? AppColors.accent : AppColors.border, width: 2),
          ),
        );
      }),
    );
  }
}

// ─── Pavé numérique ──────────────────────────────────────────────────────────

class _PinPad extends StatelessWidget {
  const _PinPad({required this.onDigit, required this.onDelete});

  final void Function(String) onDigit;
  final VoidCallback onDelete;

  static const _keys = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['', '0', 'del'],
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _keys.map((row) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: row.map((key) => _PinKey(label: key, onDigit: onDigit, onDelete: onDelete)).toList(),
        );
      }).toList(),
    );
  }
}

class _PinKey extends StatelessWidget {
  const _PinKey({required this.label, required this.onDigit, required this.onDelete});

  final String label;
  final void Function(String) onDigit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    if (label.isEmpty) return const SizedBox(width: 88, height: 72);

    final isDel = label == 'del';

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xs),
      child: SizedBox(
        width: 80,
        height: 64,
        child: Material(
          color: AppColors.bgElevated,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.md),
            onTap: isDel ? onDelete : () => onDigit(label),
            child: Center(
              child: isDel
                  ? const Icon(Icons.backspace_outlined, size: 20, color: AppColors.textSecondary)
                  : Text(label, style: AppTextStyles.h2),
            ),
          ),
        ),
      ),
    );
  }
}
