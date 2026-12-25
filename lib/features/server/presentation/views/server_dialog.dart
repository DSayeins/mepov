part of 'server_screen.dart';

class _ServerDialog extends StatefulWidget {
  const _ServerDialog({this.server});

  final Server? server;

  bool get isEditing => server != null;

  static void show(BuildContext context, {Server? server}) {
    showFormDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<ServerBloc>(),
        child: _ServerDialog(server: server),
      ),
    );
  }

  @override
  State<_ServerDialog> createState() => _ServerDialogState();
}

class _ServerDialogState extends State<_ServerDialog> {
  final _formKey        = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;

  @override
  void initState() {
    super.initState();
    _nameController    = TextEditingController(text: widget.server?.name);
    _addressController = TextEditingController(text: widget.server?.address);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.isEditing ? AppTexts.edit : AppTexts.serverAdd),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildField(
                controller: _nameController,
                label: AppTexts.serverNameLabel,
                hint: AppTexts.serverNameHint,
                autofocus: true,
              ),
              const SizedBox(height: AppSpacing.lg),
              _buildField(
                controller: _addressController,
                label: AppTexts.serverAddressLabel,
                hint: AppTexts.serverAddressHint,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return AppTexts.emptyField;
                  final val = v.trim();
                  final ipPattern     = RegExp(r'^(\d{1,3}\.){3}\d{1,3}$');
                  final domainPattern = RegExp(r'^([a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?\.)+[a-zA-Z]{2,}$');
                  if (!ipPattern.hasMatch(val) && !domainPattern.hasMatch(val)) {
                    return AppTexts.serverAddressInvalid;
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text(AppTexts.cancel)),
        FilledButton(onPressed: _submit, child: Text(widget.isEditing ? AppTexts.save : AppTexts.add)),
      ],
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    String? Function(String?)? validator,
    bool autofocus = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: AppSpacing.sm),
        Semantics(
          label: label,
          child: TextFormField(
            controller: controller,
            autofocus: autofocus,
            style: AppTextStyles.input,
            decoration: InputDecoration(hintText: hint, hintStyle: AppTextStyles.inputHint),
            validator: validator ?? (v) => (v == null || v.trim().isEmpty) ? AppTexts.emptyField : null,
          ),
        ),
      ],
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final server = Server(
      id:       widget.server?.id ?? 0,
      name:     _nameController.text.trim(),
      address:  _addressController.text.trim(),
      isActive: widget.server?.isActive ?? false,
    );
    if (widget.isEditing) {
      context.read<ServerBloc>().add(UpdateServerRequested(server));
    } else {
      context.read<ServerBloc>().add(AddServerRequested(server));
    }
    Navigator.of(context).pop();
  }
}
