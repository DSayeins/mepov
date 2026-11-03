import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/router/app_routes.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_brand.dart';
import 'package:mepov/cores/widgets/app_form_field.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/features/auth/presentation/bloc/auth_bloc.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) => const _AuthView();
}

class _AuthView extends StatefulWidget {
  const _AuthView();

  @override
  State<_AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<_AuthView> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(AuthLoginRequested(username: _usernameCtrl.text.trim(), password: _passwordCtrl.text));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          sl<UserService>().set(state.user.name, state.user.role, id: state.user.id);
          context.go(AppRoutes.launch);
        }
        if (state is AuthFailure) {
          context.showSnackBar(state.message, type: SnackBarType.error);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bgSurface,
        body: Center(
          child: SizedBox(
            width: 360,
            child: BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                final loading = state is AuthLoading;
                return Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AppLogo(),
                      const SizedBox(height: AppSpacing.xxl),
                      const AppTitle(),
                      const SizedBox(height: AppSpacing.h1),
                      Text(AppTexts.authSubtitle, style: AppTextStyles.bodyMedium, textAlign: TextAlign.center),
                      const SizedBox(height: AppSpacing.xxl),
                      AppFormField(
                        label: AppTexts.usernameLabel,
                        hint: AppTexts.usernameHint,
                        controller: _usernameCtrl,
                        enabled: !loading,
                        // Saisie directe à l'ouverture ; Entrée passe au mot de passe.
                        autofocus: true,
                        textInputAction: TextInputAction.next,
                        validator: (v) => (v == null || v.trim().isEmpty) ? AppTexts.usernameError : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppFormField(
                        label: AppTexts.passwordLabel,
                        hint: AppTexts.passwordHint,
                        controller: _passwordCtrl,
                        obscureText: true,
                        enabled: !loading,
                        onSubmitted: (_) => _submit(),
                        validator: (v) => (v == null || v.isEmpty) ? AppTexts.passwordError : null,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      SizedBox(
                        height: 44,
                        child: FilledButton(
                          onPressed: loading ? null : _submit,
                          child: loading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Text(AppTexts.authLoginButton),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
