import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/enums/date_preset.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/cores/models/cashier_summary.dart';
import 'package:mepov/cores/models/date_filter.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_date_filter_bar.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/features/cashier/presentation/bloc/cashier_bloc.dart';
import 'package:mepov/features/cashier/presentation/views/cashier_card.dart';
import 'package:mepov/features/cashier/presentation/views/cashier_detail_panel.dart';
import 'package:mepov/features/cashier/presentation/views/cashier_empty_state.dart';
import 'package:mepov/features/cashier/presentation/views/cashier_header.dart';
import 'package:mepov/features/cashier/presentation/views/cashier_summary_bar.dart';

// ─────────────────────────────────────────────
//  CASHIER SCREEN
// ─────────────────────────────────────────────

class CashierScreen extends StatelessWidget {
  const CashierScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Contrôle avant tout chargement : un non-admin ne doit ni voir ni exporter la caisse.
    if (!sl<UserService>().isAdmin) {
      return Center(child: Text(AppTexts.errorUnauthorized, style: AppTextStyles.bodySm));
    }
    return BlocProvider(
      create: (_) => sl<CashierBloc>(),
      child: const _CashierView(),
    );
  }
}

// ─────────────────────────────────────────────
//  VIEW
// ─────────────────────────────────────────────

class _CashierView extends StatefulWidget {
  const _CashierView();

  @override
  State<_CashierView> createState() => _CashierViewState();
}

class _CashierViewState extends State<_CashierView> {
  // Le mois en cours par défaut, pour ne pas charger tout l'historique au premier affichage.
  DateFilter _dateFilter = const DateFilter.preset(DatePreset.thisMonth);
  CashierEntry? _selected;

  /// Dernière liste chargée ; null avant le premier chargement et après un échec.
  List<CashierEntry>? _lastEntries;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Recharge la période choisie ; le filtre est appliqué en SQL.
  void _load() {
    final bounds = _dateFilter.bounds();
    context.read<CashierBloc>().add(LoadCashierRequested(from: bounds?.$1, to: bounds?.$2));
  }

  void _changeDateFilter(DateFilter filter) {
    setState(() => _dateFilter = filter);
    _load();
  }

  void _selectEntry(CashierEntry entry) => setState(() => _selected = _selected?.id == entry.id ? null : entry);

  void _closePanel() => setState(() => _selected = null);

  /// Remplace la journée affichée dans le panneau par sa version rechargée.
  void _refreshSelection(List<CashierEntry> entries) {
    final id = _selected?.id;
    if (id == null) return;
    setState(() => _selected = entries.where((e) => e.id == id).firstOrNull);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CashierBloc, CashierState>(
      // L'échec de chargement est affiché dans le corps de l'écran, avec « Réessayer ».
      listener: (context, state) {
        if (state is CashierExportFailure) {
          context.showSnackBar(state.message, type: SnackBarType.error);
        } else if (state is CashierExported) {
          context.showSnackBar(AppTexts.cashierExportSuccess);
        } else if (state is CashierLoaded) {
          _refreshSelection(state.entries);
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CashierHeader(onRefresh: _load),
            const SizedBox(height: AppSpacing.lg),
            AppDateFilterBar(value: _dateFilter, onChanged: _changeDateFilter),
            const SizedBox(height: AppSpacing.lg),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    return BlocBuilder<CashierBloc, CashierState>(
      buildWhen: (_, curr) =>
          curr is CashierLoading || curr is CashierInitial || curr is CashierLoaded || curr is CashierFailure,
      builder: (context, state) {
        if (state is CashierFailure) {
          _lastEntries = null;
          return _buildFailure(state.message);
        }
        if (state is CashierLoaded) _lastEntries = state.entries;

        // Pendant un rafraîchissement, la dernière liste reste affichée sous une barre de progression.
        final entries = _lastEntries;
        if (entries == null) return const Center(child: CircularProgressIndicator());
        final refreshing = state is! CashierLoaded;

        return Column(
          children: [
            SizedBox(height: 2, child: refreshing ? const LinearProgressIndicator() : null),
            Expanded(
              child: entries.isEmpty
                  ? CashierEmptyState(
                      filter: _dateFilter,
                      onClearFilter: () => _changeDateFilter(const DateFilter.none()),
                    )
                  : Column(
                      children: [
                        CashierSummaryBar(summary: CashierSummary.fromEntries(entries)),
                        const SizedBox(height: AppSpacing.lg),
                        Expanded(child: _buildList(entries)),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildList(List<CashierEntry> entries) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ListView.separated(
            itemCount: entries.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (_, i) => CashierCard(
              entry: entries[i],
              selected: _selected?.id == entries[i].id,
              onTap: () => _selectEntry(entries[i]),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          child: _selected == null ? const SizedBox.shrink() : const SizedBox(width: AppSpacing.lg),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          child: _selected == null
              ? const SizedBox.shrink()
              : CashierDetailPanel(entry: _selected!, onClose: _closePanel),
        ),
      ],
    );
  }

  /// Échec de chargement : relance sur la période en cours.
  Widget _buildFailure(String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, style: AppTextStyles.body),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(onPressed: _load, child: Text(AppTexts.cashierRetry)),
        ],
      ),
    );
  }
}
