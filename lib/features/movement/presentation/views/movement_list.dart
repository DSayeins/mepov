part of 'movement_screen.dart';

// ─────────────────────────────────────────────
//  LIST
// ─────────────────────────────────────────────

class _MovementList extends StatelessWidget {
  const _MovementList({required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MovementBloc, MovementState>(
      buildWhen: (_, curr) => curr is MovementLoading || curr is MovementInitial || curr is MovementLoaded,
      builder: (context, state) {
        final isLoading = state is MovementLoading || state is MovementInitial;
        final items = state is MovementLoaded ? state.movements : <Movement>[];

        return AppTable<Movement>(
          isLoading: isLoading,
          items: items,
          emptyIcon: Icons.swap_vert_rounded,
          emptyTitle: AppTexts.movementEmpty,
          emptySubtitle: AppTexts.movementEmptySubtitle,
          rowHeight: 56,
          actionsBuilder: (m) => [
            AppTableAction(
              icon: Icons.edit_outlined,
              hoverColor: AppColors.accent,
              onTap: () => _MovementFormDialog.show(context, productId: productId, movement: m),
            ),
          ],
          columns: [
            AppTableColumn(label: AppTexts.movementType, flex: 3, cellBuilder: (m) => _TypeCell(m.type)),
            AppTableColumn(
              label: AppTexts.productQuantity,
              flex: 2,
              cellBuilder: (m) => _QuantityDisplay(type: m.type, quantity: m.quantity),
            ),
            AppTableColumn(
              label: AppTexts.movementDetails,
              flex: 6,
              cellBuilder: (m) => _MovementDetails(movement: m),
            ),
            AppTableColumn(
              label: AppTexts.cashierDate,
              flex: 3,
              cellBuilder: (m) => Text(
                DateFormat('dd/MM/yyyy HH:mm').format(m.createdAt),
                style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
              ),
            ),
          ],
        );
      },
    );
  }
}
