import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/features/app/view/app_screen.dart';
import 'package:mepov/features/auth/view/auth_screen.dart';
import 'package:mepov/features/auth/view/bloc/auth_bloc.dart';
import 'package:mepov/features/launch/views/bloc/launch_bloc.dart';

// ─────────────────────────────────────────────
//  LAUNCH SCREEN — Écran de démarrage
// ─────────────────────────────────────────────

class LaunchScreen extends StatefulWidget {
  const LaunchScreen({super.key});

  @override
  State<LaunchScreen> createState() => _LaunchScreenState();
}

class _LaunchScreenState extends State<LaunchScreen> with NotificationMixin<LaunchScreen> {
  @override
  void initState() {
    super.initState();
    context.read<LaunchBloc>().add(const LaunchInit());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: BlocConsumer<LaunchBloc, LaunchState>(
        listener: (context, state) {
          if (state is LaunchFailure) {
            showError(state.message);
          }
        },
        builder: (context, launchState) {
          // ── Déconnexion / reconnexion pilotées par AuthBloc ──────────
          final authState = context.watch<AuthBloc>().state;
          if (authState is AuthUnauthicated) return const AuthScreen();
          if (authState is AuthAuthenticated) return AppScreen(user: authState.user);

          // ── Démarrage initial piloté par LaunchBloc ──────────────────
          if (launchState is LaunchSuccess) return const AuthScreen();
          if (launchState is LaunchSession) return AppScreen(user: launchState.user);

          // Chargement initial
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent)),
                SizedBox(height: AppSpacing.lg),
                Text(
                  'Chargement...',
                  style: TextStyle(fontFamily: 'Sora', fontSize: 14, color: AppColors.textSecondary),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
