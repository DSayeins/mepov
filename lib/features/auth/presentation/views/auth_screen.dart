import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/router/app_routes.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/cores/models/credential.dart';
import 'package:mepov/features/auth/presentation/bloc/auth_bloc.dart';

part 'auth_branding_panel.dart';
part 'auth_login_panel.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AuthBloc>(),
      child: const _AuthView(),
    );
  }
}

class _AuthView extends StatelessWidget {
  const _AuthView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) context.go(AppRoutes.home);
        if (state is AuthFailure) context.showSnackBar(state.message, type: SnackBarType.error);
      },
      child: const Scaffold(
        body: Row(
          children: [
            Expanded(flex: 5, child: _AuthBrandingPanel()),
            Expanded(flex: 4, child: _AuthLoginPanel()),
          ],
        ),
      ),
    );
  }
}
