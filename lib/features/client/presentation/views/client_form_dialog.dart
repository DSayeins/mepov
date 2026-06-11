part of 'client_screen.dart';

class _ClientFormDialog extends StatefulWidget {
  const _ClientFormDialog({this.client});

  final Client? client;

  static void show(BuildContext context, {Client? client}) {
    showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<ClientBloc>(),
        child: _ClientFormDialog(client: client),
      ),
    );
  }

  @override
  State<_ClientFormDialog> createState() => _ClientFormDialogState();
}

class _ClientFormDialogState extends State<_ClientFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;

  bool get _isEdit => widget.client != null;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.client?.name);
    _phone = TextEditingController(text: widget.client?.phone);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final client = Client(
      id: Uuid().v4(),
      name: _name.text.trim(),
      phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
      createdAt: DateTime.now(),
    );

    if (_isEdit) {
      context.read<ClientBloc>().add(
        UpdateClientRequested(widget.client!.copyWith(name: client.name, phone: client.phone)),
      );
    } else {
      context.read<ClientBloc>().add(CreateClientRequested(client));
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: SizedBox(
        width: 440,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_isEdit ? AppTexts.edit : AppTexts.clientNew, style: AppTextStyles.h2),
                const SizedBox(height: AppSpacing.xs),
                Text(_isEdit ? AppTexts.clientEditSubtitle : AppTexts.clientAddSubtitle, style: AppTextStyles.bodySm),
                const SizedBox(height: AppSpacing.xxl),
                AppFormField(
                  controller: _name,
                  label: AppTexts.clientName,
                  hint: 'Ex : Mamadou Diallo',
                  autofocus: true,
                  validator: (v) => v == null || v.trim().isEmpty ? AppTexts.emptyField : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AppFormField(
                  controller: _phone,
                  label: AppTexts.clientPhone,
                  hint: 'Ex : 77 000 00 00',
                  keyboardType: TextInputType.phone,
                  inputFormatters: [PhoneInputFormatter()],
                ),
                const SizedBox(height: AppSpacing.xxl),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text(AppTexts.cancel)),
                    const SizedBox(width: AppSpacing.sm),
                    FilledButton(onPressed: _submit, child: Text(_isEdit ? AppTexts.save : AppTexts.add)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
