import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/themes/app_theme.dart';

// ─────────────────────────────────────────────
//  PAYMENT LIST VIEW
//  Liste des paiements
// ─────────────────────────────────────────────

class PaymentListView extends StatelessWidget {
  const PaymentListView({
    super.key,
    required this.payments,
    this.onDelete,
  });

  final List<Payment> payments;
  final ValueChanged<Payment>? onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      itemCount: payments.length,
      separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final payment = payments[index];
        return _buildPaymentCard(payment, context);
      },
    );
  }

  Widget _buildPaymentCard(Payment payment, BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: const Icon(
              FontAwesomeIcons.check,
              size: 18,
              color: AppColors.success,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Convert.intToCurrency(payment.amount),
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _buildChip(
                      icon: FontAwesomeIcons.creditCard,
                      label: _formatMethod(payment.method),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    _buildChip(
                      icon: FontAwesomeIcons.calendar,
                      label: _formatDate(payment.date),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (onDelete != null) ...[
            const SizedBox(width: AppSpacing.sm),
            IconButton(
              onPressed: () => onDelete?.call(payment),
              icon: const Icon(FontAwesomeIcons.trash, size: 16),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.danger.withValues(alpha: 0.15),
                foregroundColor: AppColors.danger,
              ),
              tooltip: 'Supprimer',
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  String _formatMethod(String method) {
    switch (method) {
      case 'espèce':
        return 'Espèce';
      case 'mobile':
        return 'Mobile Money';
      case 'cheque':
        return 'Chèque';
      case 'virement':
        return 'Virement';
      default:
        return method;
    }
  }

  String _formatDate(DateTime date) {
    const months = ['Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin', 'Juil', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
