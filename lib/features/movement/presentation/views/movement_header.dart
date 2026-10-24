part of 'movement_screen.dart';

// ─────────────────────────────────────────────
//  HEADER
// ─────────────────────────────────────────────

class _MovementHeader extends StatelessWidget {
  const _MovementHeader({required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const _BackButton(),
        const SizedBox(width: AppSpacing.lg),
        // Titre + compteur
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppTexts.movementTitle, style: AppTextStyles.h1),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                // Nom et stock actuel ; buildWhen évite qu'ils disparaissent pendant un rechargement.
                BlocBuilder<ProductBloc, ProductState>(
                  buildWhen: (_, curr) => curr is ProductLoaded,
                  builder: (context, state) {
                    final product = state is ProductLoaded
                        ? state.products.where((p) => p.id == productId).firstOrNull
                        : null;
                    if (product == null) return const SizedBox.shrink();
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${product.name} · ',
                          style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary),
                        ),
                        Text(
                          AppTexts.movementCurrentStock(product.quantity),
                          style: AppTextStyles.bodySm.copyWith(
                            color: product.isOutOfStock ? AppColors.danger : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(' · ', style: AppTextStyles.bodySm.copyWith(color: AppColors.textSecondary)),
                      ],
                    );
                  },
                ),
                BlocBuilder<MovementBloc, MovementState>(
                  buildWhen: (_, curr) => curr is MovementLoaded,
                  builder: (context, state) {
                    final count = state is MovementLoaded ? state.movements.length : 0;
                    return Text(AppTexts.movementCount(count), style: AppTextStyles.bodySm);
                  },
                ),
              ],
            ),
          ],
        ),
        const Spacer(),
        // Chips de statistiques
        BlocBuilder<MovementBloc, MovementState>(
          buildWhen: (_, curr) => curr is MovementLoaded,
          builder: (context, state) {
            if (state is! MovementLoaded || state.movements.isEmpty) {
              return const SizedBox.shrink();
            }
            final movements = state.movements;
            final inCount = movements.where((m) => m.type == MovementType.stockIn).length;
            final outCount = movements.where((m) => m.type == MovementType.stockOut).length;
            final adjCount = movements.where((m) => m.type == MovementType.adjustment).length;

            return Row(
              children: [
                if (inCount > 0)
                  _StatChip(
                    count: inCount,
                    label: AppTexts.movementStockIn,
                    color: AppColors.success,
                    bg: AppColors.successSoft,
                  ),
                if (inCount > 0 && (outCount > 0 || adjCount > 0)) const SizedBox(width: AppSpacing.xs),
                if (outCount > 0)
                  _StatChip(
                    count: outCount,
                    label: AppTexts.movementStockOut,
                    color: AppColors.danger,
                    bg: AppColors.dangerSoft,
                  ),
                if (outCount > 0 && adjCount > 0) const SizedBox(width: AppSpacing.xs),
                if (adjCount > 0)
                  _StatChip(
                    count: adjCount,
                    label: AppTexts.movementAdjustment,
                    color: AppColors.warning,
                    bg: AppColors.warningSoft,
                  ),
                const SizedBox(width: AppSpacing.lg),
              ],
            );
          },
        ),
        // Bouton export
        BlocBuilder<MovementBloc, MovementState>(
          buildWhen: (_, curr) =>
              curr is MovementLoaded ||
              curr is MovementExporting ||
              curr is MovementExported ||
              curr is MovementFailure,
          builder: (context, movState) {
            return BlocBuilder<ProductBloc, ProductState>(
              buildWhen: (_, curr) => curr is ProductLoaded,
              builder: (context, prodState) {
                final product = prodState is ProductLoaded
                    ? prodState.products.where((p) => p.id == productId).firstOrNull
                    : null;
                final movements = switch (movState) {
                  MovementLoaded(:final movements) => movements,
                  MovementExporting(:final movements) => movements,
                  MovementExported(:final movements) => movements,
                  _ => null,
                };
                final isExporting = movState is MovementExporting;

                return OutlinedButton.icon(
                  onPressed: product != null && movements != null && movements.isNotEmpty && !isExporting
                      ? () => context.read<MovementBloc>().add(
                          ExportMovementsRequested(productName: product.name, movements: movements),
                        )
                      : null,
                  icon: isExporting
                      ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.download_rounded, size: 16),
                  label: const Text(AppTexts.export),
                );
              },
            );
          },
        ),
        const SizedBox(width: AppSpacing.sm),
        // Bouton rafraîchir
        AppRefreshButton(onTap: () => context.read<MovementBloc>().add(LoadMovementsRequested(productId))),
        const SizedBox(width: AppSpacing.sm),
        // Bouton ajout
        FilledButton.icon(
          onPressed: () => _MovementFormDialog.show(context, productId: productId),
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text(AppTexts.movementAdd),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  BACK BUTTON
// ─────────────────────────────────────────────

/// Bouton retour accessible au clavier : Tab pour le focus, Entrée ou Espace pour revenir.
class _BackButton extends StatefulWidget {
  const _BackButton();

  @override
  State<_BackButton> createState() => _BackButtonState();
}

class _BackButtonState extends State<_BackButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => context.pop())},
      child: GestureDetector(
        onTap: () => context.pop(),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.bgElevated,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: _focused ? AppColors.accent : AppColors.border),
          ),
          child: const Icon(Icons.arrow_back_rounded, size: 16, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  STAT CHIP
// ─────────────────────────────────────────────

class _StatChip extends StatelessWidget {
  const _StatChip({required this.count, required this.label, required this.color, required this.bg});

  final int count;
  final String label;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.sm)),
      child: Text(
        '$count $label',
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color, height: 1.4),
      ),
    );
  }
}
