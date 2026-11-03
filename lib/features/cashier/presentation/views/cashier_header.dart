import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_refresh_button.dart';
import 'package:mepov/features/cashier/presentation/bloc/cashier_bloc.dart';

/// Titre, nombre de caisses et de jours affichés, export et rafraîchissement.
class CashierHeader extends StatelessWidget {
  const CashierHeader({super.key, required this.onRefresh});

  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppTexts.cashierTitle, style: AppTextStyles.h1),
            const SizedBox(height: AppSpacing.xs),
            const _DayCount(),
          ],
        ),
        const Spacer(),
        const _ExportButton(),
        const SizedBox(width: AppSpacing.sm),
        AppRefreshButton(onTap: onRefresh),
      ],
    );
  }
}

class _DayCount extends StatelessWidget {
  const _DayCount();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CashierBloc, CashierState>(
      // Pas de reconstruction sur CashierLoading : le nombre reste affiché pendant un rafraîchissement.
      buildWhen: (_, curr) => curr is CashierLoaded || curr is CashierFailure,
      builder: (context, state) {
        if (state is! CashierLoaded) return const SizedBox.shrink();
        // Caisses (en cours et clôturées), puis jours d'avant la mise en service s'il y en a.
        final history = state.history;
        final registers = (history.current == null ? 0 : 1) + history.closed.length;
        final days = history.legacyDays.length;
        return Text(
          [
            if (registers > 0 || days == 0) AppTexts.cashierRegisterCount(registers),
            if (days > 0) '$days ${days > 1 ? AppTexts.cashierDayMany : AppTexts.cashierDayOne}',
          ].join(' · '),
          style: AppTextStyles.bodySm,
        );
      },
    );
  }
}

class _ExportButton extends StatelessWidget {
  const _ExportButton();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CashierBloc, CashierState>(
      buildWhen: (_, curr) =>
          curr is CashierLoaded ||
          curr is CashierExporting ||
          curr is CashierExported ||
          curr is CashierExportFailure ||
          curr is CashierPrintFailure ||
          curr is CashierFailure,
      builder: (context, state) {
        final entries = switch (state) {
          CashierLoaded(:final history) => history.entries,
          CashierExporting(:final entries) => entries,
          CashierExported(:final entries) => entries,
          CashierExportFailure(:final entries) => entries,
          CashierPrintFailure(:final entries) => entries,
          _ => null,
        };
        final isExporting = state is CashierExporting;
        return OutlinedButton.icon(
          onPressed: entries != null && entries.isNotEmpty && !isExporting
              ? () => context.read<CashierBloc>().add(ExportCashierRequested(entries))
              : null,
          icon: isExporting
              ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.download_rounded, size: 16),
          label: const Text(AppTexts.export),
        );
      },
    );
  }
}
