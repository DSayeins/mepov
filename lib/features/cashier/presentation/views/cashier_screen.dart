import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/enums/date_preset.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/cores/models/cashier_summary.dart';
import 'package:mepov/cores/models/date_filter.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_date_filter_bar.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/cores/widgets/section_memory.dart';
import 'package:mepov/features/cashier/domain/models/cashier_history.dart';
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

class _CashierViewState extends State<_CashierView> with SectionMemoryMixin {
  // Le mois en cours par défaut, pour ne pas charger tout l'historique au premier affichage.
  DateFilter get _dateFilter => recall('cashier.period', const DateFilter.preset(DatePreset.thisMonth));
  set _dateFilter(DateFilter value) => remember('cashier.period', value);

  CashierEntry? _selected;

  /// Dernier historique chargé ; null avant le premier chargement et après un échec.
  CashierHistory? _lastHistory;

  /// Clôture de la caisse sélectionnée ; null pour la caisse en cours ou une journée.
  CashierClosure? get _selectedClosure {
    final id = _selected?.id;
    return _lastHistory?.closed.where((r) => r.entry.id == id).firstOrNull?.closure;
  }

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

  /// Remplace la caisse affichée dans le panneau par sa version rechargée.
  void _refreshSelection(CashierHistory history) {
    final id = _selected?.id;
    if (id == null) return;
    setState(() => _selected = history.entries.where((e) => e.id == id).firstOrNull);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CashierBloc, CashierState>(
      // L'échec de chargement est affiché dans le corps de l'écran, avec « Réessayer ».
      listener: (context, state) {
        if (state is CashierExportFailure) {
          context.showSnackBar(state.message, type: SnackBarType.error);
        } else if (state is CashierPrintFailure) {
          context.showSnackBar(state.message, type: SnackBarType.error);
        } else if (state is CashierExported) {
          context.showSnackBar(AppTexts.cashierExportSuccess);
        } else if (state is CashierLoaded) {
          _refreshSelection(state.history);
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
          _lastHistory = null;
          return _buildFailure(state.message);
        }
        if (state is CashierLoaded) _lastHistory = state.history;

        // Pendant un rafraîchissement, la dernière liste reste affichée sous une barre de progression.
        final history = _lastHistory;
        if (history == null) return const Center(child: CircularProgressIndicator(semanticsLabel: AppTexts.loading));
        final entries = history.entries;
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
                        Expanded(child: _buildList(history)),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }

  /// Caisse en cours, caisses clôturées, puis jours d'avant la mise en service sous leur intertitre.
  Widget _buildList(CashierHistory history) {
    Widget card(CashierEntry entry, {CashierClosure? closure, bool isCurrent = false}) => CashierCard(
      entry: entry,
      closure: closure,
      isCurrent: isCurrent,
      selected: _selected?.id == entry.id,
      onTap: () => _selectEntry(entry),
    );

    final items = [
      if (history.current case final current?) card(current.entry, isCurrent: true),
      for (final register in history.closed) card(register.entry, closure: register.closure),
      if (history.legacyDays.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm),
          child: Text(AppTexts.cashierHistoryLegacy, style: AppTextStyles.h3),
        ),
      for (final day in history.legacyDays) card(day),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (_, i) => items[i],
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
              : CashierDetailPanel(entry: _selected!, closure: _selectedClosure, onClose: _closePanel),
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
          FilledButton(onPressed: _load, child: Text(AppTexts.retry)),
        ],
      ),
    );
  }
}
