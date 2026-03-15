import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/features/cashier/view/bloc/cashier_bloc.dart';

// ─────────────────────────────────────────────
//  CASHIER EXPORT MENU
// ─────────────────────────────────────────────

class CashierExportMenu extends StatelessWidget {
  const CashierExportMenu({
    super.key,
    required this.cashiers,
    required this.isExporting,
    this.filterStart,
    this.filterEnd,
  });

  final List<Cashier> cashiers;
  final bool isExporting;
  final DateTime? filterStart;
  final DateTime? filterEnd;

  @override
  Widget build(BuildContext context) {
    final hasData = cashiers.isNotEmpty;

    return MenuAnchor(
      menuChildren: [
        // ── Liste des caisses ────────────────
        MenuItemButton(
          leadingIcon: const Icon(FontAwesomeIcons.list, size: 14, color: AppColors.textSecondary),
          onPressed: hasData && !isExporting
              ? () => context.read<CashierBloc>().add(CashierExportExcel(cashiers))
              : null,
          child: const Text(AppTexts.cashierExportList, style: TextStyle(fontFamily: 'Sora', fontSize: 13)),
        ),

        // ── Rapport articles / période ───────
        MenuItemButton(
          leadingIcon: const Icon(FontAwesomeIcons.boxesStacked, size: 14, color: AppColors.textSecondary),
          onPressed: !isExporting
              ? () => context.read<CashierBloc>().add(
                    CashierExportProductSummary(start: filterStart, end: filterEnd),
                  )
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Rapport articles', style: TextStyle(fontFamily: 'Sora', fontSize: 13)),
              Text(
                filterStart != null && filterEnd != null ? 'Période filtrée' : 'Toutes les données',
                style: const TextStyle(fontFamily: 'Sora', fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ],
      builder: (context, controller, _) => ActionButton(
        label: isExporting ? 'Export...' : AppTexts.export,
        icon: FontAwesomeIcons.fileExport,
        size: ActionButtonSize.small,
        isLoading: isExporting,
        onPressed: () => controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}
