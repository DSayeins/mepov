part of 'product_screen.dart';

class _ProductFormDialog extends StatefulWidget {
  const _ProductFormDialog({this.product});

  final Product? product;

  static void show(BuildContext context, {Product? product}) {
    showFormDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<ProductBloc>(),
        child: _ProductFormDialog(product: product),
      ),
    );
  }

  @override
  State<_ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<_ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _purchasePrice;
  late final TextEditingController _alertThreshold;
  late final TextEditingController _description;
  late final TextEditingController _barcode;
  final _nameFocus = FocusNode();

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _name = TextEditingController(text: p?.name);
    _price = TextEditingController(text: p != null ? '${p.price}' : '');
    _purchasePrice = TextEditingController(text: p?.purchasePrice?.toString());
    _alertThreshold = TextEditingController(text: p != null ? '${p.alertThreshold}' : '0');
    _description = TextEditingController(text: p?.description);
    _barcode = TextEditingController(text: p?.barcode);
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _purchasePrice.dispose();
    _alertThreshold.dispose();
    _description.dispose();
    _barcode.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final product = Product(
      id: widget.product?.id ?? const Uuid().v4(),
      name: _name.text.trim(),
      price: int.tryParse(_price.text.replaceAll(' ', '')) ?? 0,
      // Facultatif : champ vide → prix d'achat inconnu.
      purchasePrice: int.tryParse(_purchasePrice.text.replaceAll(' ', '')),
      quantity: widget.product?.quantity ?? 0,
      alertThreshold: int.tryParse(_alertThreshold.text) ?? 0,
      description: _description.text.trim().isEmpty ? null : _description.text.trim(),
      barcode: _barcode.text.trim().isEmpty ? null : _barcode.text.trim(),
      createdAt: widget.product?.createdAt ?? DateTime.now(),
    );

    if (_isEdit) {
      context.read<ProductBloc>().add(UpdateProductRequested(product));
      Navigator.of(context).pop();
    } else {
      context.read<ProductBloc>().add(CreateProductRequested(product));

      _name.clear();
      _price.clear();
      _purchasePrice.clear();
      _alertThreshold.text = '0';
      _description.clear();
      _barcode.clear();
      // Saisie en série : prêt pour l'article suivant.
      _nameFocus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: SizedBox(
        width: 540,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: AppSpacing.xxl),
                _buildFields(),
                const SizedBox(height: AppSpacing.xxl),
                _buildActions(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_isEdit ? AppTexts.edit : AppTexts.add, style: AppTextStyles.h2),
        const SizedBox(height: AppSpacing.xs),
        Text(_isEdit ? AppTexts.productEditSubtitle : AppTexts.productAddSubtitle, style: AppTextStyles.bodySm),
      ],
    );
  }

  Widget _buildFields() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              flex: 3,
              child: _FormField(
                controller: _name,
                label: AppTexts.productName,
                hint: 'Ex : Cahier 100 pages',
                autofocus: true,
                focusNode: _nameFocus,
                validator: (v) => v == null || v.trim().isEmpty ? AppTexts.emptyField : null,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              flex: 2,
              child: _FormField(
                controller: _price,
                label: AppTexts.productPrice,
                hint: '0',
                keyboardType: TextInputType.number,
                inputFormatters: [CurrencyInputFormatter()],
                validator: (v) => v == null || v.trim().isEmpty ? AppTexts.emptyField : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _FormField(
                controller: _purchasePrice,
                label: AppTexts.productPurchasePrice,
                hint: AppTexts.productPurchasePriceHint,
                keyboardType: TextInputType.number,
                inputFormatters: [CurrencyInputFormatter()],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _FormField(
                controller: _alertThreshold,
                label: AppTexts.productAlert,
                hint: '0',
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _FormField(controller: _barcode, label: AppTexts.productBarcode, hint: 'Ex : 1234567890'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _FormField(controller: _description, label: AppTexts.productDescription, hint: AppTexts.filter),
      ],
    );
  }

  Widget _buildActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text(AppTexts.cancel)),
        const SizedBox(width: AppSpacing.sm),
        FilledButton(onPressed: _submit, child: Text(_isEdit ? AppTexts.save : AppTexts.add)),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  FORM FIELD
// ─────────────────────────────────────────────

class _FormField extends StatelessWidget {
  const _FormField({
    required this.controller,
    required this.label,
    required this.hint,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
    this.autofocus = false,
    this.focusNode,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final bool autofocus;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.inputLabel),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          label: label,
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            validator: validator,
            autofocus: autofocus,
            focusNode: focusNode,
            style: AppTextStyles.input,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTextStyles.inputHint,
              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              border: OutlineInputBorder(
                borderRadius: AppRadius.small,
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppRadius.small,
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: AppRadius.small,
                borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: AppRadius.small,
                borderSide: const BorderSide(color: AppColors.danger),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: AppRadius.small,
                borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
              ),
              filled: true,
              fillColor: AppColors.bgSurface,
            ),
          ),
        ),
      ],
    );
  }
}
