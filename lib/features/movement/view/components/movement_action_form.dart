import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_form_layout.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/features/movement/view/bloc/movement_bloc.dart';
import 'package:mepov/features/products/view/bloc/product_bloc.dart';

enum _MovementType { entree, sortie }

extension _MovementTypeX on _MovementType {
  String get label => this == _MovementType.entree ? 'Entrée de stock' : 'Sortie de stock';
  bool get isEntree => this == _MovementType.entree;
  Color get color => isEntree ? AppColors.success : AppColors.danger;
  List<String> get suggestions => isEntree
      ? ['Réapprovisionnement', 'Retour fournisseur', 'Livraison', 'Ajustement inventaire']
      : ['Vente directe', 'Perte / Casse', 'Don', 'Ajustement inventaire'];
}

// ─────────────────────────────────────────────
//  MOVEMENT ACTION FORM
// ─────────────────────────────────────────────

class MovementActionForm extends StatefulWidget {
  const MovementActionForm({super.key, required this.product});
  final Product product;

  @override
  State<MovementActionForm> createState() => _MovementActionFormState();
}

class _MovementActionFormState extends BaseFormState<MovementActionForm> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _originController = TextEditingController();
  final _destinationController = TextEditingController();
  final _descriptionController = TextEditingController();

  _MovementType _type = _MovementType.entree;

  @override
  void initState() {
    super.initState();
    _applyTypeDefaults(_type);
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _originController.dispose();
    _destinationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _applyTypeDefaults(_MovementType type) {
    setState(() {
      if (type.isEntree) {
        _destinationController.text = 'boutique';
        _originController.clear();
      } else {
        _originController.text = 'boutique';
        _destinationController.clear();
      }
      _descriptionController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MovementBloc, MovementState>(
      listener: (context, state) {
        if (state is MovementCreated) {
          Navigator.pop(context);
          showSuccess('Mouvement enregistré avec succès');
          context.read<MovementBloc>().add(MovementInit(widget.product.id));
          context.read<ProductBloc>().add(const ProductInit());
        } else if (state is MovementError) {
          showError(state.message);
        }
      },
      child: BaseFormLayout(
        title: 'Mouvement de stock',
        subtitle: widget.product.name,
        icon: FontAwesomeIcons.truckRampBox,
        gradientColors: const [Color(0xFF0EA5E9), Color(0xFF0284C7)],
        actions: [_buildSubmitButton()],
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildStockSummaryCard(),
              const SizedBox(height: AppSpacing.xl),

              // ── Sélecteur type ──
              _buildTypeSelector(),
              const SizedBox(height: AppSpacing.lg),

              // ── Quantité ──
              AppFormField(
                label: 'Quantité à transférer',
                icon: FontAwesomeIcons.boxesStacked,
                controller: _quantityController,
                hint: 'Entrez le nombre d\'unités',
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  if (value == null || value.isEmpty) return AppTexts.emptyField;
                  final qty = Convert.toint(value);
                  if (qty <= 0) return AppTexts.equalToZero;
                  if (!_type.isEntree && qty > widget.product.quantity) {
                    return 'Stock insuffisant (Max: ${widget.product.quantity})';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),

              // ── Origine ──
              AppFormField(
                label: 'Source / Origine',
                icon: FontAwesomeIcons.outdent,
                controller: _originController,
                hint: _type.isEntree ? 'Ex: Fournisseur, Magasin' : 'Position actuelle',
                enabled: _type.isEntree,
                validator: (v) => (v == null || v.isEmpty) ? AppTexts.emptyField : null,
              ),
              const SizedBox(height: AppSpacing.md),

              // ── Destination ──
              AppFormField(
                label: 'Destination',
                icon: FontAwesomeIcons.inbox,
                controller: _destinationController,
                hint: !_type.isEntree ? 'Ex: Client, Perte' : 'Position cible',
                enabled: !_type.isEntree,
                validator: (v) => (v == null || v.isEmpty) ? AppTexts.emptyField : null,
              ),
              const SizedBox(height: AppSpacing.md),

              // ── Description libre ──
              AppFormField(
                label: 'Motif / Description',
                icon: FontAwesomeIcons.alignLeft,
                controller: _descriptionController,
                hint: 'Précisez la raison du mouvement (optionnel)',
              ),
              const SizedBox(height: AppSpacing.sm),

              // ── Suggestions rapides ──
              _buildSuggestionChips(),
            ],
          ),
        ),
      ),
    );
  }

  // ── Chips de suggestion ────────────────────────

  Widget _buildSuggestionChips() {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: _type.suggestions
          .map((s) => _SuggestionChip(
                label: s,
                color: _type.color,
                onTap: () => setState(() => _descriptionController.text = s),
              ))
          .toList(),
    );
  }

  // ── Résumé stock actuel ────────────────────────

  Widget _buildStockSummaryCard() {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const SizedBox(
                width: 38,
                height: 38,
                child: Center(
                    child: Icon(FontAwesomeIcons.warehouse, size: 14, color: AppColors.accent)),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            const Expanded(
              child: Text(
                'Stock actuel disponible',
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            Text(
              '${widget.product.quantity} PCS',
              style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Sélecteur Entrée / Sortie ──────────────────

  Widget _buildTypeSelector() {
    return DecoratedBox(
      decoration: BoxDecoration(
          color: AppColors.bgElevated, borderRadius: BorderRadius.circular(AppRadius.md)),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: _MovementType.values.map((type) {
            final isSelected = _type == type;
            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() => _type = type);
                  _applyTypeDefaults(type);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? type.color : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                                color: type.color.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4))
                          ]
                        : [],
                  ),
                  child: Center(
                    child: Text(
                      type.label.toUpperCase(),
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        color: isSelected ? Colors.white : AppColors.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return BlocBuilder<MovementBloc, MovementState>(
      builder: (context, state) {
        final isLoading = state is MovementProcessing;
        return FormActionButton(
          label: isLoading ? 'Traitement...' : 'Confirmer le mouvement',
          icon: _type.isEntree ? FontAwesomeIcons.plus : FontAwesomeIcons.minus,
          variant: _type.isEntree ? ActionButtonVariant.success : ActionButtonVariant.primary,
          isLoading: isLoading,
          onPressed: _submit,
        );
      },
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final desc = _descriptionController.text.trim();
    context.read<MovementBloc>().add(
          MovementCreate(
            Movement(
              id: 0,
              productId: widget.product.id,
              type: _type.label,
              quantity: Convert.toint(_quantityController.text),
              origin: _originController.text,
              destination: _destinationController.text,
              description:
                  desc.isNotEmpty ? desc : (_type.isEntree ? 'Réapprovisionnement' : 'Sortie / Vente'),
              date: DateTime.now(),
            ),
          ),
        );
  }
}

// ─────────────────────────────────────────────
//  SUGGESTION CHIP
// ─────────────────────────────────────────────

class _SuggestionChip extends StatefulWidget {
  const _SuggestionChip(
      {required this.label, required this.color, required this.onTap});
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  State<_SuggestionChip> createState() => _SuggestionChipState();
}

class _SuggestionChipState extends State<_SuggestionChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm + 2, vertical: AppSpacing.xs + 1),
          decoration: BoxDecoration(
            color: _hovered
                ? widget.color.withValues(alpha: 0.15)
                : widget.color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppRadius.full),
            border: Border.all(
              color: _hovered
                  ? widget.color.withValues(alpha: 0.5)
                  : widget.color.withValues(alpha: 0.25),
            ),
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: widget.color,
            ),
          ),
        ),
      ),
    );
  }
}
