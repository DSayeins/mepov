import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/cores/widgets/app_tab_button.dart';
import 'package:mepov/cores/widgets/section_memory.dart';
import 'package:mepov/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mepov/features/product/presentation/bloc/product_bloc.dart';
import 'package:mepov/features/sale/presentation/bloc/sale_bloc.dart';
import 'sale_cart_panel.dart';
import 'sale_history_view.dart';
import 'sale_product_panel.dart';

// ─────────────────────────────────────────────
//  SALE SCREEN
// ─────────────────────────────────────────────

class SaleScreen extends StatefulWidget {
  const SaleScreen({super.key});

  @override
  State<SaleScreen> createState() => _SaleScreenState();
}

class _SaleScreenState extends State<SaleScreen> with SectionMemoryMixin {
  bool get _showHistory => recall('sales.history', false);
  set _showHistory(bool value) => remember('sales.history', value);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SaleBloc>(),
      child: MultiBlocListener(
        listeners: [
          BlocListener<CartBloc, CartState>(
            listener: (context, state) {
              if (state is CartFailure) {
                context.showSnackBar(state.message, type: SnackBarType.error);
              }
            },
          ),
          BlocListener<SaleBloc, SaleState>(
            listener: (context, state) {
              if (state is SaleCreated) {
                context.read<CartBloc>().add(const CartCleared());
                context.read<ProductBloc>().add(const LoadProductsRequested());
                context.showSnackBar(
                  state.type == SaleType.refund ? AppTexts.saleRefundDone : AppTexts.saleConfirm,
                  type: SnackBarType.success,
                );
              } else if (state is SaleFailure) {
                context.showSnackBar(state.message, type: SnackBarType.error);
              }
            },
          ),
        ],
        child: Column(
          children: [
            _buildToggleBar(),
            const Divider(height: 1),
            Expanded(child: _showHistory ? const SaleHistoryView() : const _SaleView()),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleBar() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
      color: AppColors.bgSurface,
      child: Row(
        children: [
          AppTabButton(
            label: AppTexts.saleCaisse,
            icon: Icons.point_of_sale_outlined,
            active: !_showHistory,
            onTap: () => setState(() => _showHistory = false),
          ),
          const SizedBox(width: AppSpacing.xs),
          if (sl<UserService>().isAdmin)
            AppTabButton(
              label: AppTexts.saleHistory,
              icon: Icons.receipt_long_outlined,
              active: _showHistory,
              onTap: () => setState(() => _showHistory = true),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  VIEW CAISSE
// ─────────────────────────────────────────────

class _SaleView extends StatefulWidget {
  const _SaleView();

  @override
  State<_SaleView> createState() => _SaleViewState();
}

class _SaleViewState extends State<_SaleView> {
  // En remboursement, le stock ne limite ni l'ajout ni la quantité (il va remonter).
  bool _refund = false;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(flex: 11, child: SaleProductPanel(refund: _refund)),
        Container(width: 1, color: AppColors.border),
        Expanded(
          flex: 9,
          child: SaleCartPanel(onRefundChanged: (refund) => setState(() => _refund = refund)),
        ),
      ],
    );
  }
}
