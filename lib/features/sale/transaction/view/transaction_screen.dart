import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/features/sale/transaction/view/bloc/transaction_bloc.dart';
import 'package:mepov/features/sale/transaction/view/components/transaction_credit_form.dart';
import 'package:mepov/features/sale/transaction/view/components/transaction_sale_form.dart';

// ─────────────────────────────────────────────
//  TRANSACTION SCREEN — Modern Design
// ─────────────────────────────────────────────

class TransactionScreen extends StatelessWidget {
  const TransactionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(),
          const SizedBox(height: AppSpacing.lg),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: const Icon(
            FontAwesomeIcons.receipt,
            size: 20,
            color: AppColors.accent,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Transactions',
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              'Vente au comptant ou à crédit',
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 11,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return BlocBuilder<TransactionBloc, TransactionState>(
      builder: (context, state) {
        int amount = 0;

        if (state is TransactionLoaded) {
          amount = context.read<TransactionBloc>().totalSales;
        }

        final hasAmount = amount > 0;

        return Column(
          children: [
            _buildActionButton(
              label: 'Crédit',
              icon: FontAwesomeIcons.handHoldingDollar,
              onPressed: hasAmount
                  ? () {
                      showDialog(
                        context: context,
                        builder: (ctx) => TransactionCreditForm(amount: amount),
                      );
                    }
                  : null,
              variant: ActionButtonVariant.primary,
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: _buildActionButton(
                label: 'Vente',
                icon: FontAwesomeIcons.moneyBillTransfer,
                onPressed: hasAmount
                    ? () {
                        showDialog(
                          context: context,
                          builder: (ctx) => TransactionSaleForm(amount: amount),
                        );
                      }
                    : null,
                variant: ActionButtonVariant.success,
                size: ActionButtonSize.large,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required VoidCallback? onPressed,
    required ActionButtonVariant variant,
    ActionButtonSize size = ActionButtonSize.medium,
  }) {
    return ActionButton(
      label: label,
      icon: icon,
      onPressed: onPressed ?? () {},
      variant: variant,
      size: size,
      isLoading: false,
    );
  }
}
