part of 'first_setup_screen.dart';

class _UserForm extends StatefulWidget {
  const _UserForm({super.key});

  @override
  State<_UserForm> createState() => _UserFormState();
}

class _UserFormState extends State<_UserForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final _pinConfirmCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _pinCtrl.dispose();
    _pinConfirmCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<FirstSetupBloc>().add(
      FirstSetupUserSubmitted(name: _nameCtrl.text.trim(), pin: _pinCtrl.text),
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
                _SetupField(
                  controller: _nameCtrl,
                  label: AppTexts.userSetupNameLabel,
                  hint: AppTexts.userSetupNameHint,
                  validator: (v) => (v == null || v.trim().isEmpty) ? AppTexts.emptyField : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                _SetupField(
                  controller: _pinCtrl,
                  label: AppTexts.userSetupPinLabel,
                  hint: '••••',
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  validator: (v) {
                    if (v == null || v.isEmpty) return AppTexts.emptyField;
                    if (v.length != 4 || int.tryParse(v) == null) return AppTexts.userSetupPinLength;
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                _SetupField(
                  controller: _pinConfirmCtrl,
                  label: AppTexts.userSetupPinConfirmLabel,
                  hint: '••••',
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  validator: (v) {
                    if (v == null || v.isEmpty) return AppTexts.emptyField;
                    if (v != _pinCtrl.text) return AppTexts.userSetupPinMismatch;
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
              ],
            ),
          ),
        ),
      ],
    );
  }
}
