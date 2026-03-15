import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/category.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/products/view/bloc/category_bloc.dart';
import 'package:mepov/features/products/view/bloc/product_bloc.dart';

// ─────────────────────────────────────────────
//  PRODUCT CREATE FORM — Modern Dialog Design
// ─────────────────────────────────────────────

class ProductCreateForm extends StatefulWidget {
  const ProductCreateForm({super.key});

  @override
  State<ProductCreateForm> createState() => _ProductCreateFormState();
}

class _ProductCreateFormState extends State<ProductCreateForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _priceController = TextEditingController();
  final _alertController = TextEditingController();

  bool _isLoading = false;
  int _selectedCategoryId = 0;

  @override
  void initState() {
    super.initState();
    _alertController.text = '0';
    context.read<CategoryBloc>().add(const CategoryInit());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _barcodeController.dispose();
    _priceController.dispose();
    _alertController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.xxl),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            const Divider(height: 1, color: AppColors.border),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: _buildForm(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ───────────────────────────────────────────
  //  HEADER
  // ───────────────────────────────────────────

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.accent, Color(0xFF2E5C9A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppRadius.xl),
          topRight: Radius.circular(AppRadius.xl),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0x33FFFFFF),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: const Icon(
              FontAwesomeIcons.boxOpen,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nouveau produit',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Remplissez les informations ci-dessous',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xCCFFFFFF),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              FontAwesomeIcons.xmark,
              color: Colors.white,
              size: 18,
            ),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0x33FFFFFF),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────
  //  FORM
  // ───────────────────────────────────────────

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildNameField(),
          const SizedBox(height: AppSpacing.md),
          _buildDescriptionField(),
          const SizedBox(height: AppSpacing.md),
          _buildBarcodeField(),
          const SizedBox(height: AppSpacing.md),
          _buildCategoryPicker(),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(child: _buildPriceField()),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: _buildAlertField()),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildSubmitButton(),
        ],
      ),
    );
  }

  Widget _buildNameField() {
    return _TextField(
      controller: _nameController,
      label: AppTexts.productName,
      hint: 'Ex: Produit A',
      icon: FontAwesomeIcons.tag,
      capitalization: true,
      validator: (value) {
        if (value == null || value.isEmpty) return AppTexts.emptyField;
        if (value.length < 3) return AppTexts.toShort;
        return null;
      },
    );
  }

  Widget _buildDescriptionField() {
    return _TextField(
      controller: _descController,
      label: AppTexts.productDescription,
      hint: 'Description du produit...',
      icon: FontAwesomeIcons.alignLeft,
      maxLines: 3,
    );
  }

  Widget _buildBarcodeField() {
    return _TextField(
      controller: _barcodeController,
      label: AppTexts.productBarcode,
      hint: 'Scanner ou entrer le code-barres',
      icon: FontAwesomeIcons.barcode,
    );
  }

  Widget _buildPriceField() {
    return _TextField(
      controller: _priceController,
      label: AppTexts.productPrice,
      hint: '0 FCFA',
      icon: FontAwesomeIcons.sackDollar,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (value) {
        if (value.isNotEmpty) {
          final intValue = Convert.toint(value);
          final currency = Convert.intToCurrency(intValue);
          _priceController.value = TextEditingValue(
            text: currency,
            selection: TextSelection.collapsed(offset: currency.length - 4),
          );
        }
      },
      validator: (value) {
        if (value == null || value.isEmpty) return AppTexts.emptyField;
        if (value == '0 FCFA') return AppTexts.equalToZero;
        return null;
      },
    );
  }

  Widget _buildCategoryPicker() {
    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, state) {
        final categories = state is CategoryLoaded ? state.categories : <Category>[];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'CATÉGORIE',
              style: TextStyle(fontFamily: 'Sora', fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                _CategoryChip(
                  label: 'Aucune',
                  color: AppColors.textMuted,
                  isSelected: _selectedCategoryId == 0,
                  onTap: () => setState(() => _selectedCategoryId = 0),
                ),
                ...categories.map(
                  (cat) => _CategoryChip(
                    label: cat.name,
                    color: cat.color,
                    isSelected: _selectedCategoryId == cat.id,
                    onTap: () => setState(() => _selectedCategoryId = cat.id),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildAlertField() {
    return _TextField(
      controller: _alertController,
      label: AppTexts.productAlert,
      hint: '0',
      icon: FontAwesomeIcons.triangleExclamation,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) return AppTexts.emptyField;
        return null;
      },
    );
  }

  Widget _buildSubmitButton() {
    return BlocConsumer<ProductBloc, ProductState>(
      listener: (context, state) {
        if (state is ProductCreated) {
          _showSuccess();
          _clearForm();
          Navigator.pop(context);
        } else if (state is ProductError) {
          _showError(state.message);
        }
      },
      builder: (context, state) {
        _isLoading = state is ProductProcessing;

        return SizedBox(
          height: 52,
          child: FilledButton.icon(
            onPressed: _isLoading ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppColors.textMuted,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
            ),
            icon: _isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(FontAwesomeIcons.plus, size: 14),
            label: Text(
              _isLoading ? 'Création...' : 'Créer le produit',
              style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      },
    );
  }

  // ───────────────────────────────────────────
  //  HELPERS
  // ───────────────────────────────────────────

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final product = Product(
        id: 0,
        name: _nameController.text.trim(),
        description: _descController.text.trim(),
        barcode: _barcodeController.text.trim(),
        price: Convert.currencyToInt(_priceController.text),
        quantity: 0,
        alert: Convert.toint(_alertController.text),
        date: DateTime.now(),
        categoryId: _selectedCategoryId,
      );

      context.read<ProductBloc>().add(ProductCreate(product));
    }
  }

  void _clearForm() {
    _nameController.clear();
    _descController.clear();
    _barcodeController.clear();
    _priceController.clear();
    _alertController.text = '0';
    _formKey.currentState?.reset();
  }

  void _showSuccess() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: AppColors.success, size: 20),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                AppTexts.productRegistered,
                style: const TextStyle(fontFamily: 'Sora', fontSize: 13),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.bgElevated,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        margin: const EdgeInsets.all(AppSpacing.lg),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: AppColors.danger, size: 20),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontFamily: 'Sora', fontSize: 13),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.bgElevated,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        margin: const EdgeInsets.all(AppSpacing.lg),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CUSTOM TEXT FIELD
// ─────────────────────────────────────────────

class _TextField extends StatefulWidget {
  const _TextField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.capitalization = false,
    this.maxLines = 1,
    this.inputFormatters,
    this.onChanged,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool capitalization;
  final int maxLines;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;

  @override
  State<_TextField> createState() => _TextFieldState();
}

class _TextFieldState extends State<_TextField> {
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (hasFocus) => setState(() => _isFocused = hasFocus),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.bgElevated,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: _isFocused ? AppColors.accent : AppColors.border,
            width: _isFocused ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              widget.icon,
              size: 16,
              color: _isFocused ? AppColors.accent : AppColors.textMuted,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.label,
                    style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  TextFormField(
                    controller: widget.controller,
                    maxLines: widget.maxLines,
                    textCapitalization: widget.capitalization ? TextCapitalization.words : TextCapitalization.none,
                    inputFormatters: widget.inputFormatters,
                    onChanged: widget.onChanged,
                    validator: widget.validator,
                    style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: widget.hint,
                      hintStyle: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 14,
                        color: AppColors.textMuted,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      isCollapsed: true,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CATEGORY CHIP
// ─────────────────────────────────────────────

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label, required this.color, required this.isSelected, required this.onTap});

  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.18) : AppColors.bgBase,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(
            color: isSelected ? color.withValues(alpha: 0.6) : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Sora',
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected ? color : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
