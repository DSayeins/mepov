part of 'sale_cart_panel.dart';

// ─────────────────────────────────────────────
//  PRINT TICKET TOGGLE
// ─────────────────────────────────────────────

/// Case « Imprimer le ticket » : la fenêtre d'impression s'ouvre après chaque vente.
class _PrintTicketToggle extends StatelessWidget {
  const _PrintTicketToggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    // Lecteur d'écran : case et libellé lus ensemble.
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: AppRadius.small,
        child: Row(
          children: [
            Checkbox(
              value: value,
              onChanged: (v) => onChanged(v ?? false),
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            const Icon(Icons.print_outlined, size: 16, color: AppColors.textMuted),
            const SizedBox(width: AppSpacing.xs),
            Text(AppTexts.saleTicketPrint, style: AppTextStyles.bodySm),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  SALE MODE TOGGLE
// ─────────────────────────────────────────────

class _SaleModeToggle extends StatelessWidget {
  const _SaleModeToggle({required this.mode, required this.onChanged});

  final _SaleMode mode;
  final ValueChanged<_SaleMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ToggleBtn(
          label: AppTexts.saleCaisse,
          icon: Icons.point_of_sale_outlined,
          active: mode == _SaleMode.caisse,
          onTap: () => onChanged(_SaleMode.caisse),
        ),
        const SizedBox(width: AppSpacing.xs),
        _ToggleBtn(
          label: AppTexts.saleCredit,
          icon: Icons.schedule_rounded,
          active: mode == _SaleMode.credit,
          onTap: () => onChanged(_SaleMode.credit),
          activeColor: AppColors.warning,
          activeSoftColor: AppColors.warningSoft,
        ),
        const SizedBox(width: AppSpacing.xs),
        _ToggleBtn(
          label: AppTexts.saleRefund,
          icon: Icons.undo_rounded,
          active: mode == _SaleMode.remboursement,
          onTap: () => onChanged(_SaleMode.remboursement),
          activeColor: AppColors.danger,
          activeSoftColor: AppColors.dangerSoft,
        ),
      ],
    );
  }
}

class _ToggleBtn extends StatefulWidget {
  const _ToggleBtn({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
    this.activeColor = AppColors.accent,
    this.activeSoftColor = AppColors.accentSoft,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  final Color activeColor;
  final Color activeSoftColor;

  @override
  State<_ToggleBtn> createState() => _ToggleBtnState();
}

class _ToggleBtnState extends State<_ToggleBtn> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final scale = _s(context);
    Color bgColor;
    if (widget.active) {
      bgColor = widget.activeSoftColor;
    } else if (_hovered) {
      bgColor = AppColors.bgHover;
    } else {
      bgColor = AppColors.bgSurface;
    }

    return Expanded(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: _Pressable(
          chosen: widget.active,
          onTap: widget.onTap,
          builder: (focused) => AnimatedContainer(
            duration: const Duration(milliseconds: 130),
            height: 32 * scale,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(
                color: focused ? AppColors.accent : (widget.active ? widget.activeColor : AppColors.border),
                width: widget.active || focused ? 1.5 : 1,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(widget.icon, size: 14, color: widget.active ? widget.activeColor : AppColors.textMuted),
                const SizedBox(width: AppSpacing.xs),
                // Panneau étroit (1366 × 720) : « Remboursement » ne tient pas en entier ; coupé avec « … »
                // plutôt que de déborder, libellé complet en info-bulle.
                Flexible(
                  child: Tooltip(
                    message: widget.label,
                    excludeFromSemantics: true,
                    waitDuration: const Duration(milliseconds: 600),
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.captionMedium.copyWith(
                        fontWeight: widget.active ? FontWeight.w600 : FontWeight.w400,
                        color: widget.active ? widget.activeColor : AppColors.textSecondary,
                      ),
                    ),
                  ),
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
//  PAYMENT GRID
// ─────────────────────────────────────────────

class _PaymentGrid extends StatelessWidget {
  const _PaymentGrid({required this.selected, required this.onChanged});

  final PaymentMethod? selected;
  final ValueChanged<PaymentMethod> onChanged;

  static const _rows = [
    [
      (PaymentMethod.cash, AppTexts.saleCash, Icons.payments_outlined),
      (PaymentMethod.card, AppTexts.saleCard, Icons.credit_card_outlined),
    ],
    [
      (PaymentMethod.nita, AppTexts.saleNita, Icons.phone_android_rounded),
      (PaymentMethod.amana, AppTexts.saleAmana, Icons.phone_android_rounded),
    ],
    [(PaymentMethod.wave, AppTexts.saleWave, Icons.phone_android_rounded)],
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _rows.map((row) {
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: Row(
            children: row.map((entry) {
              final (method, label, icon) = entry;
              return Expanded(
                child: Padding(
                  padding: entry == row.last ? EdgeInsets.zero : const EdgeInsets.only(right: AppSpacing.xs),
                  child: _PaymentButton(
                    method: method,
                    label: label,
                    icon: icon,
                    selected: selected == method,
                    onTap: () => onChanged(method),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}

class _PaymentButton extends StatefulWidget {
  const _PaymentButton({
    required this.method,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethod method;
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_PaymentButton> createState() => _PaymentButtonState();
}

class _PaymentButtonState extends State<_PaymentButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final scale = _s(context);
    const color = AppColors.accent;
    const softColor = AppColors.accentSoft;

    Color bgColor;
    if (widget.selected) {
      bgColor = softColor;
    } else if (_hovered) {
      bgColor = AppColors.bgHover;
    } else {
      bgColor = AppColors.bgSurface;
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: _Pressable(
        chosen: widget.selected,
        onTap: widget.onTap,
        builder: (focused) => AnimatedContainer(
          duration: const Duration(milliseconds: 130),
          height: 36 * scale,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(
              color: widget.selected || focused ? color : AppColors.border,
              width: widget.selected || focused ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, size: 14, color: widget.selected ? color : AppColors.textMuted),
              const SizedBox(width: AppSpacing.xs),
              Text(
                widget.label,
                style: AppTextStyles.captionMedium.copyWith(
                  fontWeight: widget.selected ? FontWeight.w600 : FontWeight.w400,
                  color: widget.selected ? color : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  PRESSABLE
// ─────────────────────────────────────────────

/// Zone cliquable accessible au clavier : Tab pour le focus, Entrée ou Espace pour activer.
/// [builder] reçoit l'état de focus pour le mettre en évidence. Désactivée si [onTap] est null.
class _Pressable extends StatefulWidget {
  const _Pressable({
    required this.onTap,
    required this.builder,
    this.cursor = SystemMouseCursors.click,
    this.label,
    this.chosen,
  });

  final VoidCallback? onTap;
  final Widget Function(bool focused) builder;
  final MouseCursor cursor;

  /// Nom lu par le lecteur d'écran, avant le contenu ; inutile si le contenu se suffit.
  final String? label;

  /// Choix exclusif (mode de vente, de paiement) : annoncé comme bouton radio, coché ou non.
  final bool? chosen;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap;
    return Semantics(
      container: true,
      button: widget.chosen == null,
      inMutuallyExclusiveGroup: widget.chosen != null,
      checked: widget.chosen,
      enabled: onTap != null,
      label: widget.label,
      child: FocusableActionDetector(
        enabled: onTap != null,
        mouseCursor: onTap != null ? widget.cursor : MouseCursor.defer,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => onTap?.call())},
        child: GestureDetector(onTap: onTap, child: widget.builder(_focused)),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  EMPTY STATE
// ─────────────────────────────────────────────

class _CartEmptyState extends StatelessWidget {
  const _CartEmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.bgElevated,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(color: AppColors.border),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.shopping_cart_outlined, size: 24, color: AppColors.textMuted),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(AppTexts.saleCartEmpty, style: AppTextStyles.h3),
          const SizedBox(height: AppSpacing.xs),
          Text(AppTexts.saleCartEmptySubtitle, style: AppTextStyles.bodySm),
        ],
      ),
    );
  }
}
