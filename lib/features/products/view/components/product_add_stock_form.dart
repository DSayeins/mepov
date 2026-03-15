import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_form_layout.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/features/movement/view/bloc/movement_bloc.dart';
import 'package:mepov/features/products/view/bloc/product_bloc.dart';

class ProductAddStockForm extends StatefulWidget {
  const ProductAddStockForm({super.key, required this.product});

  final Product product;

  @override
  State<ProductAddStockForm> createState() => _ProductAddStockFormState();
}

class _ProductAddStockFormState extends BaseFormState<ProductAddStockForm> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _supplierController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _quantityController.dispose();
    _supplierController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MovementBloc, MovementState>(
      listener: (context, state) {
        if (state is MovementCreated) {
          Navigator.pop(context);
          showSuccess('Stock ajouté avec succès');
          // Rafraîchir le produit dans la liste
          context.read<ProductBloc>().add(const ProductLoadProducts(forceRefresh: true));
        } else if (state is MovementError) {
          showError(state.message);
        }
      },
      child: BaseFormLayout(
        title: 'Ajouter du stock',
        subtitle: widget.product.name,
        icon: FontAwesomeIcons.circlePlus,
        width: 500,
        gradientColors: const [AppColors.success, Color(0xFF059669)],
        actions: [
          FormActionButton(
            label: 'Ajouter au stock',
            icon: FontAwesomeIcons.plus,
            variant: ActionButtonVariant.primary,
            onPressed: _submit,
          ),
        ],
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Informations produit ───────────
              _ProductInfoCard(product: widget.product),
              const SizedBox(height: AppSpacing.xl),

              // ── Quantité à ajouter ────────────
              AppFormField(
                label: 'Quantité à ajouter',
                icon: FontAwesomeIcons.boxOpen,
                controller: _quantityController,
                hint: 'Ex: 100',
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  if (value == null || value.isEmpty) return AppTexts.emptyField;
                  final qty = int.tryParse(value) ?? 0;
                  if (qty <= 0) return AppTexts.equalToZero;
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),

              // ── Fournisseur ───────────────────
              AppFormField(
                label: 'Fournisseur / Origine',
                icon: FontAwesomeIcons.truck,
                controller: _supplierController,
                hint: 'Ex: Fournisseur principal, Stock interne...',
                validator: (value) {
                  if (value == null || value.isEmpty) return AppTexts.emptyField;
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),

              // ── Note optionnelle ──────────────
              AppFormField(
                label: 'Note (facultatif)',
                icon: FontAwesomeIcons.noteSticky,
                controller: _noteController,
                hint: 'Ex: Livraison urgente, Promotion...',
                maxLines: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final quantity = int.parse(_quantityController.text);

      // Créer le mouvement d'entrée
      final movement = Movement(
        id: 0,
        productId: widget.product.id,
        type: 'entrée',
        quantity: quantity,
        origin: _supplierController.text.trim(),
        destination: 'Boutique', // Destination par défaut
        description: _noteController.text.trim().isEmpty ? 'Approvisionnement' : _noteController.text.trim(),
        date: DateTime.now(),
      );

      // Envoyer l'ajout de stock
      context.read<MovementBloc>().add(MovementCreate(movement));
    }
  }
}

// ─────────────────────────────────────────────
//  PRODUCT INFO CARD
// ─────────────────────────────────────────────

class _ProductInfoCard extends StatelessWidget {
  const _ProductInfoCard({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // Icône produit
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: AppColors.accentSoft, borderRadius: BorderRadius.circular(AppRadius.sm)),
            child: const Icon(FontAwesomeIcons.box, size: 20, color: AppColors.accent),
          ),
          const SizedBox(width: AppSpacing.lg),

          // Informations
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: AppTextStyles.h3),
                const SizedBox(height: AppSpacing.xs),
                Text('REF: ${product.barcode}', style: AppTextStyles.bodySmall),
              ],
            ),
          ),

          // Stock actuel
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.successSoft,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: AppColors.success.withOpacity(0.3)),
            ),
            child: Column(
              children: [
                Text('${product.quantity}', style: AppTextStyles.amountLarge.copyWith(color: AppColors.success)),
                const SizedBox(height: 2),
                Text('en stock', style: AppTextStyles.badge.copyWith(color: AppColors.success)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
