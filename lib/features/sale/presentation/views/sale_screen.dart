import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:uuid/uuid.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/models/client.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/features/client/presentation/bloc/client_bloc.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_refresh_button.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/cores/widgets/app_table.dart';
import 'package:mepov/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mepov/features/product/presentation/bloc/product_bloc.dart';
import 'package:mepov/features/sale/presentation/bloc/sale_bloc.dart';

part 'sale_product_panel.dart';
part 'sale_cart_panel.dart';
part 'sale_history_view.dart';
part 'sale_detail_panel.dart';

// ─────────────────────────────────────────────
//  SALE SCREEN
// ─────────────────────────────────────────────

class SaleScreen extends StatefulWidget {
  const SaleScreen({super.key});

  @override
  State<SaleScreen> createState() => _SaleScreenState();
}

class _SaleScreenState extends State<SaleScreen> {
  bool _showHistory = false;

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
                context.showSnackBar(AppTexts.saleConfirm, type: SnackBarType.success);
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
            Expanded(child: _showHistory ? const _SaleHistoryView() : const _SaleView()),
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
          _TabButton(
            label: AppTexts.saleCaisse,
            icon: Icons.point_of_sale_outlined,
            active: !_showHistory,
            onTap: () => setState(() => _showHistory = false),
          ),
          const SizedBox(width: AppSpacing.xs),
          if (sl<UserService>().isAdmin)
            _TabButton(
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
//  TAB BUTTON
// ─────────────────────────────────────────────

class _TabButton extends StatelessWidget {
  const _TabButton({required this.label, required this.icon, required this.active, required this.onTap});

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            color: active ? AppColors.accentSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: active ? AppColors.accent : AppColors.textMuted),
              const SizedBox(width: AppSpacing.xs),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                  color: active ? AppColors.accent : AppColors.textSecondary,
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
//  VIEW CAISSE
// ─────────────────────────────────────────────

class _SaleView extends StatelessWidget {
  const _SaleView();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(flex: 6, child: _ProductPanel()),
        Container(width: 1, color: AppColors.border),
        const Expanded(flex: 4, child: _CartPanel()),
      ],
    );
  }
}
