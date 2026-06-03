part of 'auth_screen.dart';

class _AuthLoginPanel extends StatefulWidget {
  const _AuthLoginPanel();

  @override
  State<_AuthLoginPanel> createState() => _AuthLoginPanelState();
}

class _AuthLoginPanelState extends State<_AuthLoginPanel> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  Map<String, String> _serverErrors = {};

  @override
  void initState() {
    super.initState();
    _emailController.addListener(() => _clearServerError('username'));
    _passwordController.addListener(() => _clearServerError('password'));
  }

  void _clearServerError(String field) {
    if (_serverErrors.containsKey(field)) {
      setState(() => _serverErrors = Map.from(_serverErrors)..remove(field));
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthFailure && state.errors != null) {
          setState(() {
            _serverErrors = state.errors!.map((k, v) => MapEntry(k, v.first));
          });
        }
      },
      child: _buildContent(),
    );
  }

  Widget _buildContent() {
    return Container(
      color: AppColors.bgSurface,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [_buildHeading(), const SizedBox(height: 52), _buildForm()],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CONNEXION',
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 3, color: AppColors.accent),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          AppTexts.authTitle,
          style: const TextStyle(
            fontSize: 52,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: -2,
            height: 1.0,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(AppTexts.authSubtitle, style: AppTextStyles.bodySm),
      ],
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildLineField(
            fieldKey: 'email',
            controller: _emailController,
            label: AppTexts.emailLabel,
            hint: AppTexts.emailHint,
            keyboardType: TextInputType.emailAddress,
            validator: (v) => (v == null || v.isEmpty) ? AppTexts.emailError : null,
          ),
          const SizedBox(height: AppSpacing.h1),
          _buildLineField(
            fieldKey: 'password',
            controller: _passwordController,
            label: AppTexts.passwordLabel,
            hint: AppTexts.passwordHint,
            obscureText: _obscurePassword,
            validator: (v) => (v == null || v.isEmpty) ? AppTexts.passwordError : null,
            suffix: IconButton(
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              icon: Icon(
                _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                size: 18,
                color: AppColors.textMuted,
              ),
            ),
          ),
          const SizedBox(height: 52),
          _buildSubmitButton(),
        ],
      ),
    );
  }

  Widget _buildLineField({
    required String fieldKey,
    required TextEditingController controller,
    required String label,
    required String hint,
    String? Function(String?)? validator,
    bool obscureText = false,
    TextInputType? keyboardType,
    Widget? suffix,
  }) {
    final underline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: const BorderSide(color: AppColors.border, width: 1),
    );
    final underlineFocused = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: const BorderSide(color: AppColors.textPrimary, width: 1.5),
    );
    final underlineError = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 2,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
            letterSpacing: -0.3,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 15, fontWeight: FontWeight.w400),
            suffixIcon: suffix,
            filled: true,
            fillColor: AppColors.bgBase,
            border: underline,
            enabledBorder: underline,
            focusedBorder: underlineFocused,
            errorBorder: underlineError,
            focusedErrorBorder: underlineError,
            contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
            errorText: _serverErrors[fieldKey],
            errorStyle: const TextStyle(fontSize: 12, color: AppColors.danger, height: 1.4),
            errorMaxLines: 2,
          ),
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (_, state) => state is AuthLoading || state is AuthUnauthenticated || state is AuthFailure,
      builder: (context, state) {
        final isLoading = state is AuthLoading;
        return SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: isLoading ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.textPrimary,
              disabledBackgroundColor: AppColors.bgElevated,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
              elevation: 0,
            ),
            child: isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AppTexts.authLoginButton,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      const Icon(Icons.arrow_forward_rounded, size: 16, color: Colors.white),
                    ],
                  ),
          ),
        );
      },
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
        LoginRequested(Credential(email: _emailController.text, password: _passwordController.text)),
      );
    }
  }
}
