part of 'first_setup_screen.dart';

class _ShopForm extends StatefulWidget {
  const _ShopForm({super.key});

  @override
  State<_ShopForm> createState() => _ShopFormState();
}

class _ShopFormState extends State<_ShopForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final shop = Shop(id: const Uuid().v4(), name: _nameCtrl.text.trim());
    context.read<FirstSetupBloc>().add(FirstSetupShopSubmitted(shop));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppTexts.firstSetupStep3Label, style: AppTextStyles.h2),
        const SizedBox(height: AppSpacing.sm),
        Text(AppTexts.firstSetupStep3Subtitle, style: AppTextStyles.bodySm),
        const SizedBox(height: AppSpacing.h1),
        Expanded(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppFormField(
                  controller: _nameCtrl,
                  label: AppTexts.firstSetupShopNameLabel,
                  hint: AppTexts.firstSetupShopNameHint,
                  validator: (v) => (v == null || v.trim().isEmpty) ? AppTexts.emptyField : null,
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
                          : const Text(AppTexts.firstSetupFinish),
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
