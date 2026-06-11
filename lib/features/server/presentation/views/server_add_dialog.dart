part of 'server_screen.dart';

class _ServerAddDialog extends StatefulWidget {
  const _ServerAddDialog({this.server});

  final Server? server;

  bool get isEditing => server != null;

  static void show(BuildContext context, {Server? server}) {
    showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<ServerBloc>(),
        child: _ServerAddDialog(server: server),
      ),
    );
  }

  @override
  State<_ServerAddDialog> createState() => _ServerAddDialogState();
}

class _ServerAddDialogState extends State<_ServerAddDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _portController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.server?.name);
    _addressController = TextEditingController(text: widget.server?.address);
    _portController = TextEditingController(text: widget.server?.port.toString() ?? '');
    _emailController = TextEditingController(text: widget.server?.email);
    _passwordController = TextEditingController(text: widget.server?.password);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _portController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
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
              ),
              const SizedBox(height: AppSpacing.lg),
              _buildField(
                controller: _addressController,
                label: AppTexts.serverAddressLabel,
                hint: AppTexts.serverAddressHint,
              ),
              const SizedBox(height: AppSpacing.lg),
              _buildField(
                controller: _portController,
                label: AppTexts.serverPortLabel,
                hint: AppTexts.serverPortHint,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: AppSpacing.lg),
              _buildField(
                controller: _emailController,
                label: AppTexts.emailLabel,
                hint: AppTexts.emailHint,
                keyboardType: TextInputType.emailAddress,
                required: false,
              ),
              const SizedBox(height: AppSpacing.lg),
              _buildField(
                controller: _passwordController,
                label: AppTexts.passwordLabel,
                hint: AppTexts.passwordHint,
                obscureText: true,
                required: false,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(AppTexts.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.isEditing ? AppTexts.save : AppTexts.add),
        ),
      ],
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    bool required = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: AppSpacing.sm),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          style: AppTextStyles.input,
          decoration: InputDecoration(hintText: hint, hintStyle: AppTextStyles.inputHint),
          validator: required
              ? (value) => (value == null || value.isEmpty) ? AppTexts.emptyField : null
              : null,
        ),
      ],
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final port = int.tryParse(_portController.text);
    if (port == null) return;

    final server = Server(
      id: widget.server?.id ?? 0,
      name: _nameController.text.trim(),
      address: _addressController.text.trim(),
      port: port,
      isActive: widget.server?.isActive ?? false,
      email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
      password: _passwordController.text.isEmpty ? null : _passwordController.text,
    );

    if (widget.isEditing) {
      context.read<ServerBloc>().add(UpdateServerRequested(server));
    } else {
      context.read<ServerBloc>().add(AddServerRequested(server));
    }

    Navigator.of(context).pop();
  }
}
