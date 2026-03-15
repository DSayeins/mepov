import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/refundable_sale.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/features/refund/view/bloc/refund_bloc.dart';

// ─────────────────────────────────────────────
//  REFUND SCREEN
//  Flux dédié remboursement — sans panier
// ─────────────────────────────────────────────

class RefundScreen extends StatefulWidget {
  const RefundScreen({super.key});

  @override
  State<RefundScreen> createState() => _RefundScreenState();
}

class _RefundScreenState extends State<RefundScreen>
    with NotificationMixin<RefundScreen> {
  final _searchController = TextEditingController();
  final _descController = TextEditingController();
  RefundReady? _lastReady;

  @override
  void initState() {
    super.initState();
    context.read<RefundBloc>().add(const RefundInit());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RefundBloc, RefundState>(
      buildWhen: (_, s) =>
          s is RefundLoading || s is RefundReady || s is RefundCompleted,
      listener: (context, state) {
        if (state is RefundReady) _lastReady = state;
        if (state is RefundError) showError(state.message);
        if (state is RefundCompleted) {
          showSuccess('Remboursement enregistré avec succès');
          _descController.clear();
          context.read<RefundBloc>().add(const RefundInit());
        }
      },
      builder: (context, state) {
        final ready = state is RefundReady ? state : _lastReady;
        final isLoading = state is RefundLoading;

        return BaseScreenLayout(
          header: ScreenHeader(
            title: 'Remboursements',
            subtitle: _buildSubtitle(ready),
            icon: FontAwesomeIcons.rotateLeft,
            actions: [
              ActionButton(
                label: 'Actualiser',
                icon: FontAwesomeIcons.arrowsRotate,
                variant: ActionButtonVariant.outlined,
                size: ActionButtonSize.small,
                onPressed: () {
                  _searchController.clear();
                  context.read<RefundBloc>().add(const RefundInit());
                },
              ),
            ],
          ),
          body: isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColors.accent),
                    strokeWidth: 2,
                  ),
                )
              : ready == null
                  ? const SizedBox.shrink()
                  : _buildContent(ready),
        );
      },
    );
  }

  Widget _buildContent(RefundReady state) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Panneau gauche : liste des ventes ──
        SizedBox(
          width: 340,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.bgSurface,
              border: Border(right: BorderSide(color: AppColors.border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSearchBar(state),
                Expanded(child: _buildSaleList(state)),
              ],
            ),
          ),
        ),
        // ── Panneau droit : articles + confirmation ──
        Expanded(child: _buildRightPanel(state)),
      ],
    );
  }

  // ─────────────────────────────────────────────
  //  PANNEAU GAUCHE
  // ─────────────────────────────────────────────

  Widget _buildSearchBar(RefundReady state) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.bgElevated,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            child: Row(
              children: [
                const Icon(FontAwesomeIcons.magnifyingGlass,
                    size: 12, color: AppColors.textMuted),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 13,
                        color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      hintText: 'Rechercher par client ou #vente…',
                      hintStyle: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 13,
                          color: AppColors.textMuted),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: (q) =>
                        context.read<RefundBloc>().add(RefundSearch(q)),
                  ),
                ),
                if (state.query.isNotEmpty)
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () {
                        _searchController.clear();
                        context.read<RefundBloc>().add(const RefundSearch(''));
                      },
                      child: const Icon(FontAwesomeIcons.xmark,
                          size: 11, color: AppColors.textMuted),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSaleList(RefundReady state) {
    if (state.filteredSales.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(FontAwesomeIcons.boxOpen,
                size: 32, color: AppColors.textMuted),
            const SizedBox(height: AppSpacing.md),
            Text(
              state.query.isEmpty
                  ? 'Aucune vente disponible'
                  : 'Aucun résultat pour "${state.query}"',
              style: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 13,
                  color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: state.filteredSales.length,
      separatorBuilder: (_, _) => const SizedBox(height: 4),
      itemBuilder: (_, i) => _SaleListItem(
        sale: state.filteredSales[i],
        isSelected: state.selectedSale?.id == state.filteredSales[i].id,
        onTap: () => context
            .read<RefundBloc>()
            .add(RefundSelectSale(state.filteredSales[i])),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  PANNEAU DROIT
  // ─────────────────────────────────────────────

  Widget _buildRightPanel(RefundReady state) {
    if (state.selectedSale == null) {
      return _buildEmptySelection();
    }
    if (state.isLoadingItems) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
          strokeWidth: 2,
        ),
      );
    }
    return _buildItemsPanel(state);
  }

  Widget _buildEmptySelection() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.bgSurface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: const SizedBox(
              width: 72,
              height: 72,
              child: Center(
                child: Icon(FontAwesomeIcons.handPointLeft,
                    size: 28, color: AppColors.textMuted),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text(
            'Sélectionnez une vente',
            style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary),
          ),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'Choisissez une vente dans la liste\npour sélectionner les articles à rembourser',
            style: TextStyle(
                fontFamily: 'Sora', fontSize: 12, color: AppColors.textMuted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildItemsPanel(RefundReady state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // En-tête vente sélectionnée
        _buildPanelHeader(state.selectedSale!),
        const Divider(height: 1, color: AppColors.border),

        // Liste des articles
        Expanded(
          child: state.saleItems.isEmpty
              ? const Center(
                  child: Text(
                    'Aucun article trouvé pour cette vente',
                    style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 13,
                        color: AppColors.textSecondary),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  itemCount: state.saleItems.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (_, i) => _RefundItemRow(
                    item: state.saleItems[i],
                    selectedQty: state.selectedItems[state.saleItems[i].productId] ?? 0,
                    onToggle: (selected) {
                      context.read<RefundBloc>().add(RefundUpdateItem(
                            productId: state.saleItems[i].productId,
                            quantity: selected ? state.saleItems[i].remainingQty : 0,
                          ));
                    },
                    onQtyChanged: (qty) {
                      context.read<RefundBloc>().add(RefundUpdateItem(
                            productId: state.saleItems[i].productId,
                            quantity: qty,
                          ));
                    },
                  ),
                ),
        ),

        // Barre de confirmation
        _buildConfirmBar(state),
      ],
    );
  }

  Widget _buildPanelHeader(RefundableSale sale) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.lg),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.danger.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const SizedBox(
              width: 36,
              height: 36,
              child: Center(
                child: Icon(FontAwesomeIcons.rotateLeft,
                    size: 14, color: AppColors.danger),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Vente #${sale.id}${sale.customerName != null ? ' — ${sale.customerName}' : ''}',
                  style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  '${_formatDate(sale.date)} · ${Convert.intToCurrency(sale.net)}',
                  style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 12,
                      color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          _TypeBadge(isCredit: sale.isCredit),
        ],
      ),
    );
  }

  Widget _buildConfirmBar(RefundReady state) {
    final hasSelection = state.selectedItems.isNotEmpty;
    final total = state.totalRefund;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Row(
          children: [
            // Champ description
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.bgElevated,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.border),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                  child: TextField(
                    controller: _descController,
                    style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 13,
                        color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      hintText: 'Motif du remboursement (optionnel)…',
                      hintStyle: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 13,
                          color: AppColors.textMuted),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.lg),

            // Total
            if (hasSelection) ...[
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('Total',
                      style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 11,
                          color: AppColors.textMuted)),
                  Text(
                    Convert.intToCurrency(total),
                    style: const TextStyle(
                        fontFamily: 'JetBrainsMono',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.danger),
                  ),
                ],
              ),
              const SizedBox(width: AppSpacing.lg),
            ],

            // Bouton
            FilledButton.icon(
              onPressed: hasSelection && !state.isSubmitting
                  ? () => context.read<RefundBloc>().add(
                        RefundSubmit(description: _descController.text.trim()),
                      )
                  : null,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.bgElevated,
                disabledForegroundColor: AppColors.textMuted,
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl, vertical: AppSpacing.md),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md)),
                textStyle: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 13,
                    fontWeight: FontWeight.w600),
              ),
              icon: state.isSubmitting
                  ? const SizedBox(
                      width: 13,
                      height: 13,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(FontAwesomeIcons.rotateLeft, size: 13),
              label:
                  Text(state.isSubmitting ? 'En cours…' : 'Rembourser'),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  HELPERS
  // ─────────────────────────────────────────────

  Widget _buildSubtitle(RefundReady? state) {
    final count = state?.allSales.length ?? 0;
    return Text(
      '$count vente${count > 1 ? 's' : ''} disponible${count > 1 ? 's' : ''}',
      style: const TextStyle(
          fontFamily: 'Sora', fontSize: 13, color: AppColors.textSecondary),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin',
      'Juil', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

// ─────────────────────────────────────────────
//  SALE LIST ITEM (panneau gauche)
// ─────────────────────────────────────────────

class _SaleListItem extends StatelessWidget {
  const _SaleListItem({
    required this.sale,
    required this.isSelected,
    required this.onTap,
  });

  final RefundableSale sale;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.danger.withValues(alpha: 0.08)
                : AppColors.bgSurface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: isSelected
                  ? AppColors.danger.withValues(alpha: 0.3)
                  : AppColors.border,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                // Indicateur sélection
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 3,
                  height: 40,
                  margin: const EdgeInsets.only(right: AppSpacing.md),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.danger
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),

                // Contenu
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Vente #${sale.id}',
                            style: TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? AppColors.danger
                                  : AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          _TypeBadge(isCredit: sale.isCredit),
                        ],
                      ),
                      if (sale.customerName != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          sale.customerName!,
                          style: const TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 11,
                              color: AppColors.textSecondary),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(FontAwesomeIcons.calendar,
                              size: 9, color: AppColors.textMuted),
                          const SizedBox(width: 4),
                          Text(
                            _formatDate(sale.date),
                            style: const TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 10,
                                color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Montant
                Text(
                  Convert.intToCurrency(sale.net),
                  style: const TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin',
      'Juil', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

// ─────────────────────────────────────────────
//  REFUND ITEM ROW (panneau droit)
// ─────────────────────────────────────────────

class _RefundItemRow extends StatelessWidget {
  const _RefundItemRow({
    required this.item,
    required this.selectedQty,
    required this.onToggle,
    required this.onQtyChanged,
  });

  final SaleItem item;
  final int selectedQty;
  final void Function(bool) onToggle;
  final void Function(int) onQtyChanged;

  bool get _isSelected => selectedQty > 0;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Accent bar
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 3,
              color: _isSelected
                  ? AppColors.danger
                  : AppColors.border,
            ),

            // Content
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: _isSelected
                      ? AppColors.danger.withValues(alpha: 0.04)
                      : AppColors.bgSurface,
                  border: Border(
                    top: BorderSide(color: AppColors.border),
                    right: BorderSide(color: AppColors.border),
                    bottom: BorderSide(color: AppColors.border),
                  ),
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(AppRadius.md),
                    bottomRight: Radius.circular(AppRadius.md),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                  child: Row(
                    children: [
                      // Checkbox
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () => onToggle(!_isSelected),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: _isSelected
                                  ? AppColors.danger
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: _isSelected
                                    ? AppColors.danger
                                    : AppColors.border,
                                width: 1.5,
                              ),
                            ),
                            child: _isSelected
                                ? const Icon(Icons.check,
                                    size: 13, color: Colors.white)
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),

                      // Nom produit
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name ?? 'Produit #${item.productId}',
                              style: TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: _isSelected
                                    ? AppColors.textPrimary
                                    : AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              '${Convert.intToCurrency(item.price ?? 0)} × ${item.remainingQty} remboursable${item.remainingQty > 1 ? 's' : ''}',
                              style: const TextStyle(
                                  fontFamily: 'Sora',
                                  fontSize: 11,
                                  color: AppColors.textMuted),
                            ),
                            if (item.refundedQty > 0)
                              Text(
                                '${item.refundedQty} déjà remboursé${item.refundedQty > 1 ? 's' : ''}',
                                style: const TextStyle(
                                    fontFamily: 'Sora',
                                    fontSize: 10,
                                    color: AppColors.warning),
                              ),
                          ],
                        ),
                      ),

                      // Stepper quantité (visible si sélectionné)
                      if (_isSelected) ...[
                        _QtyStepper(
                          qty: selectedQty,
                          max: item.remainingQty,
                          onChanged: onQtyChanged,
                        ),
                        const SizedBox(width: AppSpacing.lg),
                      ],

                      // Montant
                      SizedBox(
                        width: 100,
                        child: Text(
                          _isSelected
                              ? Convert.intToCurrency(
                                  (item.price ?? 0) * selectedQty)
                              : Convert.intToCurrency(item.total),
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontFamily: 'JetBrainsMono',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _isSelected
                                ? AppColors.danger
                                : AppColors.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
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
//  QTY STEPPER
// ─────────────────────────────────────────────

class _QtyStepper extends StatelessWidget {
  const _QtyStepper(
      {required this.qty, required this.max, required this.onChanged});

  final int qty;
  final int max;
  final void Function(int) onChanged;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepBtn(
            icon: FontAwesomeIcons.minus,
            onTap: qty > 1 ? () => onChanged(qty - 1) : null,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Text(
              '$qty',
              style: const TextStyle(
                fontFamily: 'JetBrainsMono',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          _StepBtn(
            icon: FontAwesomeIcons.plus,
            onTap: qty < max ? () => onChanged(qty + 1) : null,
          ),
        ],
      ),
    );
  }
}

class _StepBtn extends StatelessWidget {
  const _StepBtn({required this.icon, this.onTap});
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 28,
          height: 28,
          child: Icon(
            icon,
            size: 10,
            color: onTap != null ? AppColors.textSecondary : AppColors.border,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  TYPE BADGE
// ─────────────────────────────────────────────

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.isCredit});
  final bool isCredit;

  @override
  Widget build(BuildContext context) {
    final color = isCredit ? AppColors.warning : AppColors.accent;
    final label = isCredit ? 'CRÉDIT' : 'VENTE';
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Sora',
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: color,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
