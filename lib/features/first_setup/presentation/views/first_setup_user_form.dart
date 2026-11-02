part of 'first_setup_screen.dart';

class _UserForm extends StatefulWidget {
  const _UserForm({super.key});

  @override
  State<_UserForm> createState() => _UserFormState();
}

class _UserFormState extends State<_UserForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _passwordConfirmCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _passwordConfirmCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<FirstSetupBloc>().add(
      FirstSetupUserSubmitted(
        name: _nameCtrl.text.trim(),
        username: _usernameCtrl.text.trim(),
        password: _passwordCtrl.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppTexts.firstSetupStep1Label, style: AppTextStyles.h2),
        const SizedBox(height: AppSpacing.sm),
        Text(AppTexts.firstSetupStep1Subtitle, style: AppTextStyles.bodySm),
        const SizedBox(height: AppSpacing.h1),
        Expanded(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppFormField(
                  controller: _nameCtrl,
                  label: AppTexts.userSetupNameLabel,
                  hint: AppTexts.userSetupNameHint,
                  validator: (v) => (v == null || v.trim().isEmpty) ? AppTexts.emptyField : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppFormField(
                  controller: _usernameCtrl,
                  label: AppTexts.usernameLabel,
                  hint: AppTexts.usernameHint,
                  validator: (v) => (v == null || v.trim().isEmpty) ? AppTexts.usernameError : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppFormField(
                  controller: _passwordCtrl,
                  label: AppTexts.passwordLabel,
                  hint: AppTexts.passwordPlaceholder,
                  obscureText: true,
                  validator: (v) {
                    if (v == null || v.isEmpty) return AppTexts.passwordError;
                    if (v.length < 6) return AppTexts.passwordMinLength;
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                AppFormField(
                  controller: _passwordConfirmCtrl,
                  label: AppTexts.passwordConfirmLabel,
                  hint: AppTexts.passwordPlaceholder,
                  obscureText: true,
                  validator: (v) {
                    if (v == null || v.isEmpty) return AppTexts.passwordError;
                    if (v != _passwordCtrl.text) return AppTexts.passwordMismatch;
                    return null;
                  },
                ),
                const Spacer(),
                BlocBuilder<FirstSetupBloc, FirstSetupState>(
                  builder: (context, state) => SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: state is FirstSetupLoading ? null : _submit,
                      child: state is FirstSetupLoading
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Text(AppTexts.firstSetupNext),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                const BackupRestoreLink(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
