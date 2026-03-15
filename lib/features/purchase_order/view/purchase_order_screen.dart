import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/purchase_order.dart';
import 'package:mepov/cores/models/purchase_order_item.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/features/purchase_order/view/bloc/purchase_order_bloc.dart';
import 'package:mepov/features/purchase_order/view/components/purchase_order_create_form.dart';

// ─────────────────────────────────────────────
//  PURCHASE ORDER SCREEN
// ─────────────────────────────────────────────

class PurchaseOrderScreen extends StatefulWidget {
  const PurchaseOrderScreen({super.key});

  @override
  State<PurchaseOrderScreen> createState() => _PurchaseOrderScreenState();
}

class _PurchaseOrderScreenState extends State<PurchaseOrderScreen>
    with NotificationMixin<PurchaseOrderScreen> {
  bool _showPendingOnly = false;

  @override
  void initState() {
    super.initState();
    context.read<PurchaseOrderBloc>().add(const PurchaseOrderInit());
  }

  void _showCreateForm() {
    showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<PurchaseOrderBloc>(),
        child: const PurchaseOrderCreateForm(),
      ),
    );
  }

  void _confirmReceive(PurchaseOrder order) {
    showDialog(
      context: context,
      builder: (_) => _ReceiveDialog(
        order: order,
        onConfirm: () => context.read<PurchaseOrderBloc>().add(PurchaseOrderReceive(order)),
      ),
    );
  }

  void _confirmDelete(PurchaseOrder order) {
    showDialog(
      context: context,
      builder: (_) => _DeleteDialog(
        order: order,
        onConfirm: () => context.read<PurchaseOrderBloc>().add(PurchaseOrderDelete(order.id)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PurchaseOrderBloc, PurchaseOrderState>(
      listener: (context, state) {
        if (state is PurchaseOrderReceived) showSuccess('Stock mis à jour — bon réceptionné');
        if (state is PurchaseOrderCreated) showSuccess('Bon de commande créé');
        if (state is PurchaseOrderDeleted) showSuccess('Bon de commande supprimé');
        if (state is PurchaseOrderError) showError(state.message);
      },
      builder: (context, state) {
        List<PurchaseOrder> orders = state is PurchaseOrderLoaded ? state.orders : [];
        final pendingCount = orders.where((o) => o.isPending).length;

        if (_showPendingOnly) {
          orders = orders.where((o) => o.isPending).toList();
        }

        return BaseScreenLayout(
          header: ScreenHeader(
            title: 'Approvisionnements',
            subtitle: Text(
              '${orders.length} bon${orders.length > 1 ? 's' : ''}${pendingCount > 0 ? ' · $pendingCount en attente' : ''}',
              style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary,
              ),
            ),
            icon: FontAwesomeIcons.fileLines,
            actions: [
              if (pendingCount > 0)
                ActionButton(
                  label: _showPendingOnly ? 'Tout afficher' : 'En attente ($pendingCount)',
                  icon: _showPendingOnly ? FontAwesomeIcons.listUl : FontAwesomeIcons.clock,
                  size: ActionButtonSize.small,
                  variant: _showPendingOnly ? ActionButtonVariant.outlined : ActionButtonVariant.warning,
                  onPressed: () => setState(() => _showPendingOnly = !_showPendingOnly),
                ),
              ActionButton(
                label: 'Nouveau bon',
                icon: FontAwesomeIcons.plus,
                onPressed: _showCreateForm,
              ),
            ],
          ),
          body: ContentSwitcher<PurchaseOrder>(
            data: orders,
            isLoading: state is PurchaseOrderLoading,
            error: state is PurchaseOrderError ? state.message : null,
            emptyIcon: FontAwesomeIcons.fileLines,
            emptyMessage: 'Aucun bon de commande',
            emptySubtitle: 'Créez votre premier bon de commande fournisseur',
            onRetry: () => context.read<PurchaseOrderBloc>().add(const PurchaseOrderInit()),
            onBuildSuccess: (items) => _PurchaseOrderListView(
              orders: items,
              onReceive: _confirmReceive,
              onDelete: _confirmDelete,
              onLoadItems: (id) => context.read<PurchaseOrderBloc>().add(PurchaseOrderLoadItems(id)),
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────
//  LIST VIEW
// ─────────────────────────────────────────────

class _PurchaseOrderListView extends StatelessWidget {
  const _PurchaseOrderListView({
    required this.orders,
    required this.onReceive,
    required this.onDelete,
    required this.onLoadItems,
  });

  final List<PurchaseOrder> orders;
  final ValueChanged<PurchaseOrder> onReceive;
  final ValueChanged<PurchaseOrder> onDelete;
  final ValueChanged<int> onLoadItems;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (_, i) => _PurchaseOrderCard(
        order: orders[i],
        onReceive: onReceive,
        onDelete: onDelete,
        onLoadItems: onLoadItems,
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  PURCHASE ORDER CARD
// ─────────────────────────────────────────────

class _PurchaseOrderCard extends StatefulWidget {
  const _PurchaseOrderCard({
    required this.order,
    required this.onReceive,
    required this.onDelete,
    required this.onLoadItems,
  });

  final PurchaseOrder order;
  final ValueChanged<PurchaseOrder> onReceive;
  final ValueChanged<PurchaseOrder> onDelete;
  final ValueChanged<int> onLoadItems;

  @override
  State<_PurchaseOrderCard> createState() => _PurchaseOrderCardState();
}

class _PurchaseOrderCardState extends State<_PurchaseOrderCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final o = widget.order;
    final isPending = o.isPending;
    final statusColor = isPending ? AppColors.warning : AppColors.success;
    final statusLabel = isPending ? 'En attente' : 'Réceptionné';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: _expanded ? AppColors.borderStrong : AppColors.border),
      ),
      child: Column(
        children: [
          // ── En-tête ──────────────────────────
          InkWell(
            onTap: () {
              setState(() => _expanded = !_expanded);
              if (!_expanded) widget.onLoadItems(o.id);
            },
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  // Numéro BC
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.accentSoft,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('BC', style: AppTextStyles.label.copyWith(color: AppColors.accent, fontSize: 9)),
                        Text('#${o.id}', style: AppTextStyles.bodyStrong.copyWith(color: AppColors.accent, fontSize: 13)),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),

                  // Infos
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(o.supplierName, style: AppTextStyles.bodyStrong),
                        const SizedBox(height: 2),
                        Text(
                          DateFormat('dd/MM/yyyy').format(o.date),
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ),

                  // Montant
                  Text(
                    Convert.intToCurrency(o.totalAmount),
                    style: AppTextStyles.amountLarge.copyWith(fontSize: 14),
                  ),
                  const SizedBox(width: AppSpacing.md),

                  // Badge statut
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                    ),
                    child: Text(statusLabel, style: AppTextStyles.badge.copyWith(color: statusColor)),
                  ),
                  const SizedBox(width: AppSpacing.sm),

                  // Actions
                  if (isPending) ...[
                    ActionButton(
                      label: 'Réceptionner',
                      icon: FontAwesomeIcons.boxOpen,
                      size: ActionButtonSize.small,
                      variant: ActionButtonVariant.success,
                      onPressed: () => widget.onReceive(o),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    IconButton(
                      onPressed: () => widget.onDelete(o),
                      icon: const Icon(FontAwesomeIcons.trash, size: 13, color: AppColors.danger),
                      tooltip: 'Supprimer',
                    ),
                  ],

                  Icon(
                    _expanded ? FontAwesomeIcons.chevronUp : FontAwesomeIcons.chevronDown,
                    size: 11,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),

          // ── Lignes (expanded) ─────────────────
          if (_expanded)
            BlocBuilder<PurchaseOrderBloc, PurchaseOrderState>(
              builder: (context, state) {
                if (state is PurchaseOrderItemsLoaded && state.orderId == o.id) {
                  return _ItemsTable(items: state.items, notes: o.notes);
                }
                return const Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: Center(child: CircularProgressIndicator()),
                );
              },
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  ITEMS TABLE
// ─────────────────────────────────────────────

class _ItemsTable extends StatelessWidget {
  const _ItemsTable({required this.items, required this.notes});
  final List<PurchaseOrderItem> items;
  final String notes;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.bgBase,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête tableau
          Row(
            children: [
              const Expanded(flex: 3, child: _ColHeader('Article')),
              const SizedBox(width: AppSpacing.sm),
              const _ColHeader('Qté'),
              const SizedBox(width: AppSpacing.sm),
              const _ColHeader('Prix unit.'),
              const SizedBox(width: AppSpacing.sm),
              const _ColHeader('Total'),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: AppSpacing.sm),

          // Lignes
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Row(
              children: [
                Expanded(flex: 3, child: Text(item.productName, style: AppTextStyles.body)),
                const SizedBox(width: AppSpacing.sm),
                SizedBox(width: 40, child: Text('${item.quantity}', style: AppTextStyles.body, textAlign: TextAlign.right)),
                const SizedBox(width: AppSpacing.sm),
                SizedBox(width: 90, child: Text(Convert.intToCurrency(item.unitPrice), style: AppTextStyles.body, textAlign: TextAlign.right)),
                const SizedBox(width: AppSpacing.sm),
                SizedBox(width: 90, child: Text(Convert.intToCurrency(item.totalPrice), style: AppTextStyles.bodyStrong.copyWith(color: AppColors.accent), textAlign: TextAlign.right)),
              ],
            ),
          )),

          if (notes.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: AppSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(FontAwesomeIcons.noteSticky, size: 12, color: AppColors.textMuted),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(notes, style: AppTextStyles.bodySmall)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ColHeader extends StatelessWidget {
  const _ColHeader(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontFamily: 'Sora',
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: AppColors.textMuted,
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  DIALOGS
// ─────────────────────────────────────────────

class _ReceiveDialog extends StatelessWidget {
  const _ReceiveDialog({required this.order, required this.onConfirm});
  final PurchaseOrder order;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.border),
      ),
      title: Row(
        children: [
          const Icon(FontAwesomeIcons.boxOpen, color: AppColors.success, size: 16),
          const SizedBox(width: 10),
          Text('Réceptionner le bon', style: AppTextStyles.bodyStrong.copyWith(fontSize: 15)),
        ],
      ),
      content: Text(
        'Réceptionner BC#${order.id} de ${order.supplierName} ?\nLe stock des articles sera mis à jour.',
        style: AppTextStyles.body,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Annuler', style: AppTextStyles.body.copyWith(color: AppColors.textSecondary)),
        ),
        FilledButton(
          onPressed: () { Navigator.pop(context); onConfirm(); },
          style: FilledButton.styleFrom(backgroundColor: AppColors.success),
          child: const Text('Réceptionner'),
        ),
      ],
    );
  }
}

class _DeleteDialog extends StatelessWidget {
  const _DeleteDialog({required this.order, required this.onConfirm});
  final PurchaseOrder order;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.border),
      ),
      title: Row(
        children: [
          const Icon(FontAwesomeIcons.trash, color: AppColors.danger, size: 16),
          const SizedBox(width: 10),
          Text('Supprimer le bon de commande', style: AppTextStyles.bodyStrong.copyWith(fontSize: 15)),
        ],
      ),
      content: Text('Supprimer BC#${order.id} de ${order.supplierName} ?', style: AppTextStyles.body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Annuler', style: AppTextStyles.body.copyWith(color: AppColors.textSecondary)),
        ),
        FilledButton(
          onPressed: () { Navigator.pop(context); onConfirm(); },
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          child: const Text('Supprimer'),
        ),
      ],
    );
  }
}
