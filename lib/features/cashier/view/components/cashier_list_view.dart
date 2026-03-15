import 'package:flutter/material.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/features/cashier/view/components/cashier_list_item.dart';

class CashierListView extends StatelessWidget {
  const CashierListView({
    super.key,
    required this.cashiers,
    required this.onViewExpenses,
    required this.onViewPayments,
    required this.onViewRefunds,
    this.loadingCashierId,
    this.loadingDetailType,
  });

  final List<Cashier> cashiers;
  final void Function(Cashier) onViewExpenses;
  final void Function(Cashier) onViewPayments;
  final void Function(Cashier) onViewRefunds;

  /// Id de la caisse dont un détail est en cours de chargement
  final int? loadingCashierId;

  /// 'expenses' | 'payments' | 'refunds' | null
  final String? loadingDetailType;

  @override
  Widget build(BuildContext context) {
    // Les plus récentes en tête : date desc, id desc comme tiebreaker
    // (les dates étant stockées à minuit, plusieurs caisses du même jour
    // ont la même date → on départage par id auto-incrémenté)
    final sorted = [...cashiers]..sort((a, b) {
      final cmp = b.date.compareTo(a.date);
      return cmp != 0 ? cmp : b.id.compareTo(a.id);
    });

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.sm, AppSpacing.xl, AppSpacing.xl),
      itemCount: sorted.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm + 2),
      itemBuilder: (context, index) {
        final cashier = sorted[index];
        final isSelected = cashier.id == loadingCashierId;
        return CashierListItem(
          cashier: cashier,
          onViewExpenses: () => onViewExpenses(cashier),
          onViewPayments: () => onViewPayments(cashier),
          onViewRefunds: () => onViewRefunds(cashier),
          isLoadingExpenses: isSelected && loadingDetailType == 'expenses',
          isLoadingPayments: isSelected && loadingDetailType == 'payments',
          isLoadingRefunds: isSelected && loadingDetailType == 'refunds',
        );
      },
    );
  }
}
