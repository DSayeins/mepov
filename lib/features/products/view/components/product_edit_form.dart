import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/category.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/widgets/base_form_layout.dart';
import 'package:mepov/features/products/view/bloc/category_bloc.dart';
import 'package:mepov/features/products/view/bloc/product_bloc.dart';

class ProductEditForm extends StatefulWidget {
  const ProductEditForm({super.key, required this.product});
  final Product product;

  @override
  State<ProductEditForm> createState() => _ProductEditFormState();
}

class _ProductEditFormState extends BaseFormState<ProductEditForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _barcodeController;
  late final TextEditingController _priceController;
  late final TextEditingController _alertController;
  final _nameFocus = FocusNode();
  int _selectedCategoryId = 0;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _selectedCategoryId = p.categoryId;
    _nameController = TextEditingController(text: p.name);
    _descController = TextEditingController(text: p.description);
    _barcodeController = TextEditingController(text: p.barcode);
    _priceController = TextEditingController(text: Convert.intToCurrency(p.price));
    _alertController = TextEditingController(text: p.alert.toString());
    HardwareKeyboard.instance.addHandler(_handleKeyPress);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyPress);
    _nameFocus.dispose();
    _nameController.dispose();
    _descController.dispose();
    _barcodeController.dispose();
    _priceController.dispose();
    _alertController.dispose();
    super.dispose();
  }

  bool _handleKeyPress(KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.escape) {
        Navigator.pop(context);
        return true;
      }
      if (event.logicalKey == LogicalKeyboardKey.enter && HardwareKeyboard.instance.isControlPressed) {
        _submit();
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProductBloc, ProductState>(
      listener: (context, state) {
        if (state is ProductUpdated) {
          showSuccess(AppTexts.productUpdated);
          Navigator.pop(context);
        } else if (state is ProductError) {
          showError(state.message);
        }
      },
      builder: (context, state) {
        final isLoading = state is ProductProcessing;

        return BaseFormLayout(
          title: 'Modifier le produit',
          subtitle: widget.product.name,
          icon: FontAwesomeIcons.penToSquare,
          gradientColors: const [Color(0xFFF59E0B), Color(0xFFD97706)],
          actions: [
            FormActionButton(
              label: isLoading ? 'Mise à jour en cours...' : 'Mettre à jour le produit',
              icon: FontAwesomeIcons.rotate,
              isLoading: isLoading,
              onPressed: _submit,
            ),
          ],
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _buildInfoCard(),
                const SizedBox(height: AppSpacing.xl),
                AppFormField(
                  label: AppTexts.productName,
                  hint: 'Ex: Huile de moteur synthétique',
                  icon: FontAwesomeIcons.tag,
                  controller: _nameController,
                  focusNode: _nameFocus,
                  autoFocus: true,
                  validator: (v) =>
                      (v == null || v.isEmpty) ? AppTexts.emptyField : (v.length < 3 ? AppTexts.toShort : null),
                ),
                const SizedBox(height: AppSpacing.md),
                AppFormField(
                  label: AppTexts.productDescription,
                  hint: 'Ajouter une description détaillée...',
                  icon: FontAwesomeIcons.alignLeft,
                  controller: _descController,
                  maxLines: 3,
                ),
                const SizedBox(height: AppSpacing.md),
                AppFormField(
                  label: AppTexts.productBarcode,
                  hint: 'Scanner ou saisir le code-barres',
                  icon: FontAwesomeIcons.barcode,
                  controller: _barcodeController,
                ),
                const SizedBox(height: AppSpacing.md),
                _buildCategoryPicker(),
                const SizedBox(height: AppSpacing.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppFormField(
                        label: AppTexts.productPrice,
                        hint: '0 FCFA',
                        icon: FontAwesomeIcons.sackDollar,
                        controller: _priceController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        onChanged: _formatCurrency,
                        validator: (v) => (v == null || v.isEmpty || v == '0 FCFA') ? AppTexts.emptyField : null,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: AppFormField(
                        label: AppTexts.productAlert,
                        hint: 'Ex: 10',
                        icon: FontAwesomeIcons.bell,
                        controller: _alertController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        validator: (v) => (v == null || v.isEmpty) ? AppTexts.emptyField : null,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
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
                _EditCategoryChip(
                  label: 'Aucune',
                  color: AppColors.textMuted,
                  isSelected: _selectedCategoryId == 0,
                  onTap: () => setState(() => _selectedCategoryId = 0),
                ),
                ...categories.map(
                  (cat) => _EditCategoryChip(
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

  void _formatCurrency(String value) {
    if (value.isNotEmpty) {
      final currency = Convert.intToCurrency(Convert.toint(value));
      _priceController.value = TextEditingValue(
        text: currency,
        selection: TextSelection.collapsed(offset: currency.length - 4),
      );
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final updatedProduct = widget.product.copyWith(
        name: _nameController.text.trim(),
        description: _descController.text.trim(),
        barcode: _barcodeController.text.trim(),
        price: Convert.currencyToInt(_priceController.text),
        alert: Convert.toint(_alertController.text),
        categoryId: _selectedCategoryId,
      );
      context.read<ProductBloc>().add(ProductUpdate(updatedProduct));
    }
  }

  Widget _buildInfoCard() {
    final statusColor = _getStockColor();
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: AppColors.accentSoft, borderRadius: BorderRadius.circular(AppRadius.sm)),
            child: const Icon(FontAwesomeIcons.boxOpen, size: 16, color: AppColors.accent),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Informations générales', style: AppTextStyles.label),
                const SizedBox(height: 2),
                Text('RÉF: #${widget.product.id}', style: AppTextStyles.bodySmall),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: statusColor.withOpacity(0.2)),
            ),
            child: Column(
              children: [
                Text('${widget.product.quantity}', style: AppTextStyles.amountLarge.copyWith(color: statusColor)),
                const SizedBox(height: 2),
                Text(_getStockStatus().toUpperCase(), style: AppTextStyles.badge.copyWith(color: statusColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getStockStatus() {
    if (widget.product.quantity <= widget.product.alert) return 'Rupture';
    if (widget.product.quantity <= widget.product.alert + 10) return 'Faible';
    return 'En stock';
  }

  Color _getStockColor() {
    if (widget.product.quantity <= widget.product.alert) return AppColors.danger;
    if (widget.product.quantity <= widget.product.alert + 10) return AppColors.warning;
    return AppColors.success;
  }
}

class _EditCategoryChip extends StatelessWidget {
  const _EditCategoryChip({required this.label, required this.color, required this.isSelected, required this.onTap});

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
