import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/cart_data.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/features/sale/cart/view/bloc/cart_bloc.dart';
import 'package:mepov/features/sale/cart/view/components/cart_edit_form.dart';
import 'package:mepov/features/sale/cart/view/components/cart_list_view.dart';
import 'package:mepov/features/sale/home/view/bloc/sale_bloc.dart';
import 'package:mepov/features/sale/transaction/view/components/transaction_credit_form.dart';
import 'package:mepov/features/sale/transaction/view/components/transaction_sale_form.dart';

// ─────────────────────────────────────────────
//  CART SCREEN
// ─────────────────────────────────────────────

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> with NotificationMixin<CartScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocListener<CartBloc, CartState>(
      listener: (context, state) {
        if (state is CartError) showError(state.message);
        if (state is CartEmptied) {
          showInfo('Panier vidé');
          context.read<SaleBloc>().add(const SaleCalculate([]));
        }
        if (state is CartUpdated) {
          context.read<SaleBloc>().add(SaleCalculate(state.carts));
        }
      },
      child: BlocBuilder<CartBloc, CartState>(
        builder: (context, state) {
          final carts = state is CartUpdated ? state.carts : <CartData>[];
          final hasItems = carts.isNotEmpty;
          final discount = carts.fold(0, (sum, c) => sum + c.discount);
          final total = carts.fold(0, (sum, c) => sum + c.totalPrice);

          return DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.bgSurface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                // ── Header ───────────────────────
                _CartHeader(
                  count: carts.length,
                  hasItems: hasItems,
                  onClear: () => context.read<CartBloc>().add(const CartEmpty()),
                ),

                const Divider(height: 1, color: AppColors.border),

                // ── Liste ────────────────────────
                Expanded(
                  child: ContentSwitcher<CartData>(
                    data: carts,
                    emptyIcon: FontAwesomeIcons.cartShopping,
                    emptyMessage: 'Panier vide',
                    emptySubtitle: 'Ajoutez des produits pour commencer',
                    onBuildSuccess: (items) => CartListView(
                      carts: items,
                      onEdit: (cart) => showDialog(
                        context: context,
                        builder: (_) => CartEditForm(cart: cart),
                      ),
                      onDelete: (cart) => context.read<CartBloc>().add(CartDelete(cart)),
                    ),
                  ),
                ),

                // ── Footer actions ───────────────
                BlocBuilder<SaleBloc, SaleState>(
                  buildWhen: (_, current) =>
                      current is SaleProcessing ||
                      current is SaleCompleted ||
                      current is SaleError ||
                      current is SaleInitial ||
                      current is SaleCalculated,
                  builder: (context, saleState) => _CartFooter(
                    total: total,
                    discount: discount,
                    hasItems: hasItems,
                    isProcessing: saleState is SaleProcessing,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CART HEADER
// ─────────────────────────────────────────────

class _CartHeader extends StatelessWidget {
  const _CartHeader({required this.count, required this.hasItems, required this.onClear});

  final int count;
  final bool hasItems;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const SizedBox(
              width: 36,
              height: 36,
              child: Icon(FontAwesomeIcons.cartShopping, size: 15, color: AppColors.accent),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Panier',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  hasItems ? '$count article${count > 1 ? 's' : ''}' : 'Aucun article',
                  style: const TextStyle(fontFamily: 'Sora', fontSize: 11, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: hasItems ? 1.0 : 0.3,
            child: IconButton(
              onPressed: hasItems ? onClear : null,
              icon: const Icon(FontAwesomeIcons.trash, size: 14),
              tooltip: 'Vider le panier',
              style: IconButton.styleFrom(
                backgroundColor: AppColors.danger.withValues(alpha: 0.12),
                foregroundColor: AppColors.danger,
                disabledBackgroundColor: AppColors.bgElevated,
                disabledForegroundColor: AppColors.textMuted,
                padding: const EdgeInsets.all(AppSpacing.sm),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CART FOOTER
//  Total + boutons d'action dans l'ordre :
//  Remboursement | Crédit | Valider la vente
// ─────────────────────────────────────────────

class _CartFooter extends StatelessWidget {
  const _CartFooter({required this.total, required this.discount, required this.hasItems, required this.isProcessing});

  final int total;
  final int discount;
  final bool hasItems;
  final bool isProcessing;

  void _show(BuildContext context, Widget form) {
    showDialog(context: context, builder: (_) => form);
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        border: Border(top: BorderSide(color: AppColors.border)),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppRadius.lg)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Total ─────────────────────────
            _TotalRow(total: total, discount: discount, hasItems: hasItems),
            const SizedBox(height: AppSpacing.md),

            // ── Boutons ───────────────────────
            Row(
              children: [
                // Crédit
                Expanded(
                  child: _FooterButton(
                    label: 'Crédit',
                    icon: FontAwesomeIcons.handHoldingDollar,
                    color: AppColors.accent,
                    enabled: hasItems && !isProcessing,
                    onTap: () => _show(context, TransactionCreditForm(amount: total)),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),

                // Valider la vente (bouton principal)
                Expanded(
                  flex: 2,
                  child: _FooterButton(
                    label: isProcessing ? 'Traitement…' : 'Valider la vente',
                    icon: isProcessing ? FontAwesomeIcons.spinner : FontAwesomeIcons.moneyBillTransfer,
                    color: AppColors.success,
                    enabled: hasItems && !isProcessing,
                    primary: true,
                    onTap: () => _show(context, TransactionSaleForm(amount: total)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  TOTAL ROW
// ─────────────────────────────────────────────

class _TotalRow extends StatelessWidget {
  const _TotalRow({required this.total, required this.discount, required this.hasItems});

  final int total;
  final int discount;
  final bool hasItems;

  @override
  Widget build(BuildContext context) {
    final hasDiscount = hasItems && discount > 0;
    final brut = total + discount;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Détail brut/remise (visible seulement si remise) ──
        if (hasDiscount) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Brut',
                style: TextStyle(fontFamily: 'Sora', fontSize: 11, color: AppColors.textMuted),
              ),
              Text(
                Convert.intToCurrency(brut),
                style: const TextStyle(fontFamily: 'Sora', fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Remise',
                style: TextStyle(fontFamily: 'Sora', fontSize: 11, color: AppColors.danger),
              ),
              Text(
                '- ${Convert.intToCurrency(discount)}',
                style: const TextStyle(fontFamily: 'Sora', fontSize: 11, color: AppColors.danger),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 6),
        ],

        // ── Total net ──
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              hasDiscount ? 'Net à payer' : 'Total',
              style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(anim),
                  child: child,
                ),
              ),
              child: Text(
                hasItems ? Convert.intToCurrency(total) : '—',
                key: ValueKey(total),
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: hasItems ? AppColors.accent : AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  FOOTER BUTTON
// ─────────────────────────────────────────────

class _FooterButton extends StatelessWidget {
  const _FooterButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.enabled,
    required this.onTap,
    this.primary = false,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool enabled;
  final bool primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: enabled ? 1.0 : 0.35,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
        child: GestureDetector(
          onTap: enabled ? onTap : null,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: primary ? color : color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: primary ? null : Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + 2, horizontal: AppSpacing.sm),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 12, color: primary ? Colors.white : color),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: primary ? Colors.white : color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
