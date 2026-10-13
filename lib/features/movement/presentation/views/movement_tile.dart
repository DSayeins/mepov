part of 'movement_screen.dart';

// ─────────────────────────────────────────────
//  TYPE CELL
// ─────────────────────────────────────────────

class _TypeCell extends StatelessWidget {
  const _TypeCell(this.type);

  final MovementType type;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color color, Color bg, String label) = switch (type) {
      MovementType.stockIn    => (Icons.south_rounded,   AppColors.success, AppColors.successSoft, AppTexts.movementStockIn),
      MovementType.stockOut   => (Icons.north_rounded,   AppColors.danger,  AppColors.dangerSoft,  AppTexts.movementStockOut),
      MovementType.adjustment => (Icons.tune_rounded,    AppColors.warning, AppColors.warningSoft, AppTexts.movementAdjustment),
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(icon, size: 13, color: color),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          label,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: color),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  QUANTITY DISPLAY
// ─────────────────────────────────────────────

class _QuantityDisplay extends StatelessWidget {
  const _QuantityDisplay({required this.type, required this.quantity});

  final MovementType type;
  final int quantity;

  @override
  Widget build(BuildContext context) {
    final (String prefix, Color color) = switch (type) {
      MovementType.stockIn    => ('+', AppColors.success),
      MovementType.stockOut   => ('−', AppColors.danger),
      MovementType.adjustment => ('=', AppColors.warning),
    };

    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: prefix,
            style: TextStyle(
              fontFamily: 'JetBrainsMono',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: color.withValues(alpha: 0.55),
            ),
          ),
          TextSpan(
            text: ' ${Convert.numberToDisplay(quantity)}',
            style: TextStyle(
              fontFamily: 'JetBrainsMono',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  MOVEMENT DETAILS
// ─────────────────────────────────────────────

class _MovementDetails extends StatelessWidget {
  const _MovementDetails({required this.movement});

  final Movement movement;

  /// Motif lisible : « Vente #3f9c2a1b » au lieu de l'identifiant complet de la vente ;
  /// « Transfert » pour un transfert sans motif.
  static String? _displayReason(Movement m) {
    String withRef(String label) {
      final ref = m.reason?.split('#').last ?? '';
      return ref.isEmpty ? label : '$label #${ref.length > 8 ? ref.substring(0, 8) : ref}';
    }

    return switch (m.source) {
      MovementSource.sale => withRef(AppTexts.movementSourceSale),
      MovementSource.refund => withRef(AppTexts.movementSourceRefund),
      MovementSource.transfer => m.reason ?? AppTexts.movementSourceTransfer,
      MovementSource.manual || MovementSource.unknown => m.reason,
    };
  }

  @override
  Widget build(BuildContext context) {
    final origin      = movement.origin;
    final destination = movement.destination;
    final reason      = _displayReason(movement);
    final hasFlow     = origin != null || destination != null;

    if (!hasFlow && reason == null) {
      return Text('—', style: AppTextStyles.body.copyWith(color: AppColors.textMuted));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasFlow)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (origin != null)
                Flexible(
                  child: Text(origin, style: AppTextStyles.bodyMedium, overflow: TextOverflow.ellipsis),
                ),
              if (origin != null && destination != null) ...[
                const SizedBox(width: AppSpacing.xs),
                const Icon(Icons.arrow_forward_rounded, size: 11, color: AppColors.textMuted),
                const SizedBox(width: AppSpacing.xs),
              ],
              if (destination != null)
                Flexible(
                  child: Text(destination, style: AppTextStyles.bodyMedium, overflow: TextOverflow.ellipsis),
                ),
            ],
          ),
        if (hasFlow && reason != null) const SizedBox(height: 2),
        if (reason != null)
          Text(
            reason,
            style: hasFlow ? AppTextStyles.bodySm : AppTextStyles.bodyMedium,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }
}
