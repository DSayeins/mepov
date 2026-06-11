part of 'first_setup_screen.dart';

class _ServerForm extends StatefulWidget {
  const _ServerForm({super.key});

  @override
  State<_ServerForm> createState() => _ServerFormState();
}

class _ServerFormState extends State<_ServerForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _portCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _portCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final server = Server(
      id: 0,
      name: _nameCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      port: int.parse(_portCtrl.text.trim()),
      isActive: true,
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
    );
    context.read<FirstSetupBloc>().add(FirstSetupServerSubmitted(server));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppTexts.firstSetupStep2Label, style: AppTextStyles.h2),
        const SizedBox(height: AppSpacing.sm),
        Text(AppTexts.firstSetupStep2Subtitle, style: AppTextStyles.bodySm),
        const SizedBox(height: AppSpacing.h1),
        Expanded(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SetupField(
                  controller: _nameCtrl,
                  label: AppTexts.serverNameLabel,
                  hint: AppTexts.serverNameHint,
                  validator: (v) => (v == null || v.trim().isEmpty) ? AppTexts.emptyField : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: _SetupField(
                        controller: _addressCtrl,
                        label: AppTexts.serverAddressLabel,
                        hint: AppTexts.serverAddressHint,
                        validator: (v) => (v == null || v.trim().isEmpty) ? AppTexts.emptyField : null,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      flex: 1,
                      child: _SetupField(
                        controller: _portCtrl,
                        label: AppTexts.serverPortLabel,
                        hint: AppTexts.serverPortHint,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        validator: (v) => (v == null || v.trim().isEmpty) ? AppTexts.emptyField : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                _SetupField(
                  controller: _emailCtrl,
                  label: AppTexts.serverEmailLabel,
                  hint: AppTexts.serverEmailHint,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => (v == null || v.trim().isEmpty) ? AppTexts.emptyField : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                _SetupField(
                  controller: _passwordCtrl,
                  label: AppTexts.serverPasswordLabel,
                  hint: AppTexts.serverPasswordHint,
                  obscureText: true,
                  validator: (v) => (v == null || v.isEmpty) ? AppTexts.emptyField : null,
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
