part of 'movement_screen.dart';

// ─────────────────────────────────────────────
//  MOVEMENT FORM DIALOG
// ─────────────────────────────────────────────

class _MovementFormDialog extends StatefulWidget {
  const _MovementFormDialog({required this.productId, this.movement});

  final String productId;
  final Movement? movement;

  static void show(BuildContext context, {required String productId, Movement? movement}) {
    showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<MovementBloc>(),
        child: _MovementFormDialog(productId: productId, movement: movement),
      ),
    );
  }

  @override
  State<_MovementFormDialog> createState() => _MovementFormDialogState();
}

class _MovementFormDialogState extends State<_MovementFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _quantity = TextEditingController();
  late final TextEditingController _origin;
  late final TextEditingController _destination;
  late final TextEditingController _reason;
  late MovementType _type;

  bool get _isEdit => widget.movement != null;

  @override
  void initState() {
    super.initState();
    final m = widget.movement;
    _type = m?.type ?? MovementType.stockIn;
    _origin = TextEditingController(text: m?.origin);
    _destination = TextEditingController(text: m?.destination);
    _reason = TextEditingController(text: m?.reason);
  }

  @override
  void dispose() {
    _quantity.dispose();
    _origin.dispose();
    _destination.dispose();
    _reason.dispose();
    super.dispose();
  }

  Color get _accentColor => switch (_type) {
    MovementType.stockIn => AppColors.success,
    MovementType.stockOut => AppColors.danger,
    MovementType.adjustment => AppColors.warning,
  };

  Color get _accentSoft => switch (_type) {
    MovementType.stockIn => AppColors.successSoft,
    MovementType.stockOut => AppColors.dangerSoft,
    MovementType.adjustment => AppColors.warningSoft,
  };

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final origin = _origin.text.trim().isEmpty ? null : _origin.text.trim();
    final destination = _destination.text.trim().isEmpty ? null : _destination.text.trim();
    final reason = _reason.text.trim().isEmpty ? null : _reason.text.trim();

    if (_isEdit) {
      context.read<MovementBloc>().add(
        UpdateMovementRequested(widget.movement!.copyWith(origin: origin, destination: destination, reason: reason)),
      );
    } else {
      context.read<MovementBloc>().add(
        CreateMovementRequested(
          Movement(
            productId: widget.productId,
            type: _type,
            quantity: int.tryParse(_quantity.text) ?? 0,
            origin: origin,
            destination: destination,
            reason: reason,
            id: Uuid().v4(),
            createdAt: DateTime.now(),
          ),
        ),
      );
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Bande couleur en haut
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 4,
              decoration: BoxDecoration(
                color: _accentColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: AppSpacing.xxl),
                    _buildTypeSelector(),
                    if (!_isEdit) ...[const SizedBox(height: AppSpacing.md), _buildQuantityField()],
                    const SizedBox(height: AppSpacing.md),
                    _buildFlowFields(),
                    const SizedBox(height: AppSpacing.md),
                    AppFormField(
                      controller: _reason,
                      label: AppTexts.movementReason,
                      hint: AppTexts.movementReasonHint,
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    _buildActions(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 36,
          height: 36,
          decoration: BoxDecoration(color: _accentSoft, borderRadius: BorderRadius.circular(AppRadius.sm)),
          child: Icon(_typeIcon(_type), size: 18, color: _accentColor),
        ),
        const SizedBox(width: AppSpacing.md),
        // Expanded : le sous-titre passe à la ligne au lieu de déborder du dialogue (480 px).
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_isEdit ? AppTexts.edit : AppTexts.movementAdd, style: AppTextStyles.h2),
              const SizedBox(height: 2),
              Text(_isEdit ? AppTexts.movementEditSubtitle : AppTexts.movementAddSubtitle, style: AppTextStyles.bodySm),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppTexts.movementType, style: AppTextStyles.inputLabel),
        const SizedBox(height: AppSpacing.xs),
        IgnorePointer(
          ignoring: _isEdit,
          child: Opacity(
            opacity: _isEdit ? 0.5 : 1,
            child: Row(
              children: [
                for (final type in MovementType.values) ...[
                  Expanded(
                    child: _TypeOption(
                      type: type,
                      selected: _type == type,
                      enabled: !_isEdit,
                      onTap: () => setState(() => _type = type),
                    ),
                  ),
                  if (type != MovementType.adjustment) const SizedBox(width: AppSpacing.xs),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Stock du produit d'après la liste chargée ; null si elle n'est pas disponible
  /// (la vérification en base reste la garantie).
  int? _availableStock() {
    final state = context.read<ProductBloc>().state;
    return state is ProductLoaded ? state.products.where((p) => p.id == widget.productId).firstOrNull?.quantity : null;
  }

  Widget _buildQuantityField() {
    return AppFormField(
      controller: _quantity,
      label: AppTexts.productQuantity,
      hint: AppTexts.movementQuantityHint,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (v) {
        if (v == null || v.trim().isEmpty) return AppTexts.emptyField;
        final quantity = int.tryParse(v) ?? 0;
        // Un ajustement fixe le nouveau stock : 0 est valide (inventaire sans reste).
        if (quantity <= 0 && _type != MovementType.adjustment) return AppTexts.equalToZero;
        final available = _availableStock();
        if (_type == MovementType.stockOut && available != null && quantity > available) {
          return AppTexts.movementInsufficientStock(available);
        }
        return null;
      },
    );
  }

  Widget _buildFlowFields() {
    return Row(
      children: [
        Expanded(
          child: AppFormField(
            controller: _origin,
            label: AppTexts.movementOrigin,
            hint: AppTexts.movementOriginHint,
            enabled: _type != MovementType.stockOut,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: AppFormField(
            controller: _destination,
            label: AppTexts.movementDestination,
            hint: AppTexts.movementDestinationHint,
            enabled: _type != MovementType.stockIn,
          ),
        ),
      ],
    );
  }

  Widget _buildActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text(AppTexts.cancel)),
        const SizedBox(width: AppSpacing.sm),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(backgroundColor: _accentColor),
          child: Text(_isEdit ? AppTexts.save : AppTexts.add),
        ),
      ],
    );
  }

  static Color _typeColor(MovementType type) => switch (type) {
    MovementType.stockIn => AppColors.success,
    MovementType.stockOut => AppColors.danger,
    MovementType.adjustment => AppColors.warning,
  };

  static Color _typeSoftColor(MovementType type) => switch (type) {
    MovementType.stockIn => AppColors.successSoft,
    MovementType.stockOut => AppColors.dangerSoft,
    MovementType.adjustment => AppColors.warningSoft,
  };

  static IconData _typeIcon(MovementType type) => switch (type) {
    MovementType.stockIn => Icons.south_rounded,
    MovementType.stockOut => Icons.north_rounded,
    MovementType.adjustment => Icons.tune_rounded,
  };
}

// ─────────────────────────────────────────────
//  TYPE OPTION
// ─────────────────────────────────────────────

/// Choix du type, accessible au clavier : Tab pour le focus, Entrée ou Espace pour sélectionner.
class _TypeOption extends StatefulWidget {
  const _TypeOption({required this.type, required this.selected, required this.enabled, required this.onTap});

  final MovementType type;
  final bool selected;

  /// Faux en modification : le type n'est plus modifiable, ni à la souris ni au clavier.
  final bool enabled;
  final VoidCallback onTap;

  @override
  State<_TypeOption> createState() => _TypeOptionState();
}

class _TypeOptionState extends State<_TypeOption> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final type = widget.type;
    final selected = widget.selected;
    final color = _MovementFormDialogState._typeColor(type);
    final softColor = _MovementFormDialogState._typeSoftColor(type);
    final icon = _MovementFormDialogState._typeIcon(type);
    final label = type.label;
    final border = _focused
        ? AppColors.accent
        : selected
        ? color
        : AppColors.border;

    return FocusableActionDetector(
      enabled: widget.enabled,
      mouseCursor: SystemMouseCursors.click,
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap())},
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: AppSpacing.xs),
          decoration: BoxDecoration(
            color: selected ? softColor : AppColors.bgElevated,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: border, width: selected || _focused ? 1.5 : 1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: selected ? color : AppColors.textMuted),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? color : AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
