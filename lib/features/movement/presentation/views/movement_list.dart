part of 'movement_screen.dart';

// ─────────────────────────────────────────────
//  LIST
// ─────────────────────────────────────────────

class _MovementList extends StatefulWidget {
  const _MovementList({required this.productId});

  final String productId;

  @override
  State<_MovementList> createState() => _MovementListState();
}

class _MovementListState extends State<_MovementList> {
  /// Dernière liste chargée : un échec de création ou de modification ne la remplace pas.
  List<Movement>? _lastMovements;

  String get productId => widget.productId;

  void _reload() => context.read<MovementBloc>().add(LoadMovementsRequested(productId));

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MovementBloc, MovementState>(
      buildWhen: (_, curr) =>
          curr is MovementLoading || curr is MovementInitial || curr is MovementLoaded || curr is MovementFailure,
      builder: (context, state) {
        if (state is MovementLoaded) _lastMovements = state.movements;
        // Échec sans liste chargée (premier chargement) : message et relance.
        if (state is MovementFailure && _lastMovements == null) return _buildFailure(state.message);

        final isLoading = (state is MovementLoading || state is MovementInitial) && _lastMovements == null;
        final items = _lastMovements ?? <Movement>[];

        return AppTable<Movement>(
          isLoading: isLoading,
          items: items,
          emptyIcon: Icons.swap_vert_rounded,
          emptyTitle: AppTexts.movementEmpty,
          emptySubtitle: AppTexts.movementEmptySubtitle,
          rowHeight: 56,
          // Seuls les mouvements saisis à la main sont modifiables.
          actionsBuilder: (m) => [
            if (m.isManual)
              AppTableAction(
                icon: Icons.edit_outlined,
                hoverColor: AppColors.accent,
                tooltip: AppTexts.edit,
                onTap: () => _MovementFormDialog.show(context, productId: productId, movement: m),
              )
            else
              const SizedBox(width: AppTableAction.size),
          ],
          columns: [
            AppTableColumn(label: AppTexts.movementType, width: const AppColumnWidth.intrinsic(), cellBuilder: (m) => _TypeCell(m.type)),
            AppTableColumn(
              label: AppTexts.productQuantity,
              width: const AppColumnWidth.intrinsic(),
              cellBuilder: (m) => _QuantityDisplay(type: m.type, quantity: m.quantity),
            ),
            AppTableColumn(
              label: AppTexts.movementDetails,
              flex: 6,
              cellBuilder: (m) => _MovementDetails(movement: m),
            ),
            AppTableColumn(
              label: AppTexts.movementDate,
              width: const AppColumnWidth.intrinsic(),
              cellBuilder: (m) => Text(
                Convert.dateTimeToDisplay(m.createdAt),
                style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFailure(String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, style: AppTextStyles.body),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(onPressed: _reload, child: const Text(AppTexts.retry)),
        ],
      ),
    );
  }
}
