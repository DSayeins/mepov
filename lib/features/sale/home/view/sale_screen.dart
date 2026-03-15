import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/features/sale/cart/view/cart_screen.dart';
import 'package:mepov/features/sale/product/view/sale_product_screen.dart';
import 'package:mepov/features/transaction_history/transaction_history_screen.dart';

// ─────────────────────────────────────────────
//  SALE SCREEN — Modern Design
// ─────────────────────────────────────────────

class SaleScreen extends StatelessWidget {
  const SaleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseScreenLayout(
      header: ScreenHeader(
        title: 'Vente',
        subtitle: const Text(
          'Sélectionnez des produits et ajoutez-les au panier',
          style: TextStyle(
            fontFamily: 'Sora',
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
          ),
        ),
        icon: FontAwesomeIcons.cartShopping,
        actions: [
          ActionButton(
            label: 'Historique',
            icon: FontAwesomeIcons.clockRotateLeft,
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => Dialog(
                  insetPadding: const EdgeInsets.all(AppSpacing.xl),
                  backgroundColor: Colors.transparent,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.85,
                      maxHeight: MediaQuery.of(context).size.height * 0.88,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      child: const TransactionHistoryScreen(),
                    ),
                  ),
                ),
              );
            },
            size: ActionButtonSize.small,
            variant: ActionButtonVariant.outlined,
          ),
        ],
      ),
      body: const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            Expanded(flex: 3, child: SaleProductScreen()),
            SizedBox(width: AppSpacing.lg),
            Expanded(flex: 2, child: CartScreen()),
          ],
        ),
      ),
    );
  }
}
