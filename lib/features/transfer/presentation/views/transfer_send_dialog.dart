import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_form_field.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/features/product/presentation/bloc/product_bloc.dart';
import 'package:mepov/features/transfer/presentation/bloc/destination_bloc.dart';
import 'package:mepov/features/transfer/presentation/bloc/transfer_bloc.dart';

// ─────────────────────────────────────────────
//  TRANSFER SEND DIALOG
// ─────────────────────────────────────────────

class TransferSendDialog extends StatefulWidget {
  const TransferSendDialog._();

  static void show(BuildContext context, {VoidCallback? onSent}) {
    final productBloc  = context.read<ProductBloc>();
    final destinationBloc = context.read<DestinationBloc>();

    // Charge les produits si pas encore chargés
    if (productBloc.state is! ProductLoaded) {
      productBloc.add(const LoadProductsRequested());
    }

    showDialog<void>(
      // Formulaire : un clic à côté ne ferme pas (saisie perdue) ; Échap non plus, seul Annuler ferme.
      barrierDismissible: false,
      context: context,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => sl<TransferBloc>()),
          BlocProvider.value(value: productBloc),
          BlocProvider.value(value: destinationBloc),
        ],
        child: BlocListener<TransferBloc, TransferState>(
          listener: (ctx, state) {
            if (state is TransferSent) {
              Navigator.of(ctx).pop();
              final msg = state.queued ? AppTexts.transferSentQueued : AppTexts.transferSentSuccess;
              context.showSnackBar(msg, type: SnackBarType.success);
              onSent?.call();
            } else if (state is TransferFailure) {
              context.showSnackBar(state.message, type: SnackBarType.error);
            }
          },
          child: const TransferSendDialog._(),
        ),
      ),
    );
  }

  @override
  State<TransferSendDialog> createState() => _TransferSendDialogState();
}

class _TransferSendDialogState extends State<TransferSendDialog> {
  final _formKey       = GlobalKey<FormState>();
  final _quantityCtrl  = TextEditingController();

  Product? _selectedProduct;
  Shop?    _selectedShop;

  @override
  void dispose() {
    _quantityCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<TransferBloc>().add(
      SendTransferRequested(
        toShop:      _selectedShop!,
        productName: _selectedProduct!.name,
        quantity:    int.parse(_quantityCtrl.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
      child: SizedBox(
        width: 420,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppTexts.transferSendTitle, style: AppTextStyles.h2),
                const SizedBox(height: AppSpacing.xl),
                _DestinationDropdown(
                  onChanged: (s) => setState(() => _selectedShop = s),
                ),
                const SizedBox(height: AppSpacing.md),
                _ProductSearchField(
                  selected: _selectedProduct,
                  onChanged: (p) => setState(() => _selectedProduct = p),
                ),
                const SizedBox(height: AppSpacing.md),
                AppFormField(
                  controller: _quantityCtrl,
                  label: AppTexts.transferQuantityLabel,
                  hint: AppTexts.transferQuantityHint,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) {
                    final n = int.tryParse(v ?? '');
                    if (n == null || n <= 0) return AppTexts.transferQuantityError;
                    if (_selectedProduct != null && n > _selectedProduct!.quantity) {
                      return AppTexts.transferQuantityExceedsStock;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.xl),
                BlocBuilder<TransferBloc, TransferState>(
                  builder: (context, state) {
                    final isLoading = state is TransferLoading;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: isLoading ? null : () => Navigator.of(context).pop(),
                          child: const Text(AppTexts.cancel),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        FilledButton.icon(
                          onPressed: isLoading ? null : _submit,
                          icon: isLoading
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(strokeWidth: 1.5, color: Colors.white),
                                )
                              : const Icon(Icons.send_rounded, size: 16),
                          label: const Text(AppTexts.transferSend),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  DESTINATION DROPDOWN
// ─────────────────────────────────────────────

/// Boutiques du serveur (GET /api/shops), ou leur cache hors ligne.
class _DestinationDropdown extends StatelessWidget {
  const _DestinationDropdown({required this.onChanged});

  final ValueChanged<Shop?> onChanged;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DestinationBloc, DestinationState>(
      builder: (context, state) {
        final shops = state is DestinationLoaded ? state.shops : <Shop>[];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppTexts.transferToShopLabel, style: AppTextStyles.inputLabel),
            const SizedBox(height: AppSpacing.xs),
            DropdownButtonFormField<Shop>(
              initialValue: null,
              hint: Text(AppTexts.transferSelectShop, style: AppTextStyles.inputHint),
              isExpanded: true,
              validator: (v) => v == null ? AppTexts.emptyField : null,
              items: shops
                  .map((s) => DropdownMenuItem(value: s, child: Text(s.name, style: AppTextStyles.input)))
                  .toList(),
              onChanged: onChanged,
              decoration: _dropdownDecoration(),
            ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  PRODUCT SEARCH FIELD
// ─────────────────────────────────────────────

class _ProductSearchField extends StatelessWidget {
  const _ProductSearchField({required this.selected, required this.onChanged});

  final Product? selected;
  final ValueChanged<Product?> onChanged;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        final products = state is ProductLoaded
            ? state.products.where((p) => p.quantity > 0).toList()
            : <Product>[];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppTexts.transferProductLabel, style: AppTextStyles.inputLabel),
            const SizedBox(height: AppSpacing.xs),
            TextFormField(
              readOnly: true,
              controller: TextEditingController(text: selected?.name ?? ''),
              style: AppTextStyles.input,
              validator: (_) => selected == null ? AppTexts.emptyField : null,
              decoration: _dropdownDecoration().copyWith(
                hintText: AppTexts.transferSelectProduct,
                hintStyle: AppTextStyles.inputHint,
                suffixIcon: const Icon(Icons.arrow_drop_down, color: AppColors.textMuted),
              ),
              onTap: () async {
                final result = await _showProductPicker(context, products, selected);
                if (result != null) onChanged(result);
              },
            ),
          ],
        );
      },
    );
  }

  Future<Product?> _showProductPicker(
    BuildContext context,
    List<Product> products,
    Product? current,
  ) {
    return showDialog<Product>(
      context: context,
      builder: (dialogCtx) => _ProductPickerDialog(products: products, selected: current),
    );
  }
}

class _ProductPickerDialog extends StatefulWidget {
  const _ProductPickerDialog({required this.products, this.selected});

  final List<Product> products;
  final Product? selected;

  @override
  State<_ProductPickerDialog> createState() => _ProductPickerDialogState();
}

class _ProductPickerDialogState extends State<_ProductPickerDialog> {
  final _searchCtrl = TextEditingController();
  List<Product> _filtered = [];

  @override
  void initState() {
    super.initState();
    _filtered = widget.products;
    _searchCtrl.addListener(_onSearch);
  }

  void _onSearch() {
    final q = _searchCtrl.text.toLowerCase();
    setState(() {
      _filtered = q.isEmpty
          ? widget.products
          : widget.products.where((p) => p.name.toLowerCase().contains(q)).toList();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
      child: SizedBox(
        width: 420,
        height: 460,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xl, AppSpacing.xl, AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppTexts.transferSelectProduct, style: AppTextStyles.h2),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _searchCtrl,
                    autofocus: true,
                    style: AppTextStyles.input,
                    decoration: InputDecoration(
                      hintText: AppTexts.search,
                      hintStyle: AppTextStyles.inputHint,
                      prefixIcon: const Icon(Icons.search_rounded, size: 18, color: AppColors.textMuted),
                      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                      border: OutlineInputBorder(borderRadius: AppRadius.small, borderSide: const BorderSide(color: AppColors.border)),
                      enabledBorder: OutlineInputBorder(borderRadius: AppRadius.small, borderSide: const BorderSide(color: AppColors.border)),
                      focusedBorder: OutlineInputBorder(borderRadius: AppRadius.small, borderSide: const BorderSide(color: AppColors.accent, width: 1.5)),
                      filled: true,
                      fillColor: AppColors.bgSurface,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: _filtered.isEmpty
                  ? Center(
                      child: Text(AppTexts.noData, style: AppTextStyles.bodySm.copyWith(color: AppColors.textMuted)),
                    )
                  : ListView.builder(
                      itemCount: _filtered.length,
                      itemBuilder: (_, i) {
                        final p = _filtered[i];
                        final isSelected = widget.selected?.id == p.id;
                        return ListTile(
                          selected: isSelected,
                          selectedTileColor: AppColors.accentSoft,
                          title: Text(p.name, style: AppTextStyles.bodyMedium),
                          trailing: Text(
                            'Stock : ${p.quantity}',
                            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
                          ),
                          onTap: () => Navigator.of(context).pop(p),
                        );
                      },
                    ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(AppTexts.cancel),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  SHARED DROPDOWN DECORATION
// ─────────────────────────────────────────────

InputDecoration _dropdownDecoration() => InputDecoration(
  contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
  border: OutlineInputBorder(borderRadius: AppRadius.small, borderSide: const BorderSide(color: AppColors.border)),
  enabledBorder: OutlineInputBorder(borderRadius: AppRadius.small, borderSide: const BorderSide(color: AppColors.border)),
  focusedBorder: OutlineInputBorder(borderRadius: AppRadius.small, borderSide: const BorderSide(color: AppColors.accent, width: 1.5)),
  errorBorder: OutlineInputBorder(borderRadius: AppRadius.small, borderSide: const BorderSide(color: AppColors.danger)),
  focusedErrorBorder: OutlineInputBorder(borderRadius: AppRadius.small, borderSide: const BorderSide(color: AppColors.danger, width: 1.5)),
  filled: true,
  fillColor: AppColors.bgSurface,
);
