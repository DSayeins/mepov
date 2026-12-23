import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/enums/date_preset.dart';
import 'package:mepov/cores/models/date_filter.dart';
import 'package:mepov/cores/widgets/app_date_filter_bar.dart';
import 'package:mepov/cores/widgets/app_filter_chip.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_refresh_button.dart';
import 'package:mepov/cores/widgets/app_search_field.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/cores/widgets/app_table.dart';
import 'package:mepov/cores/widgets/section_memory.dart';
import 'package:mepov/features/sale/presentation/bloc/sale_bloc.dart';
import 'sale_detail_panel.dart';

// ─────────────────────────────────────────────
//  SALE HISTORY VIEW
// ─────────────────────────────────────────────

class SaleHistoryView extends StatefulWidget {
  const SaleHistoryView({super.key});

  @override
  State<SaleHistoryView> createState() => _SaleHistoryViewState();
}

class _SaleHistoryViewState extends State<SaleHistoryView> with SectionMemoryMixin {
  List<Sale> _sales = [];
  bool _salesLoading = true;
  // Échec du chargement : affiché par la table avec « Réessayer » (sans lui, spinner sans fin).
  String? _salesError;
  bool _isExporting  = false;
  Sale? _selectedSale;

  SaleType? get _typeFilter => recall('sales.history.type', null);
  set _typeFilter(SaleType? value) => remember('sales.history.type', value);
  SaleStatus? get _statusFilter => recall('sales.history.status', null);
  set _statusFilter(SaleStatus? value) => remember('sales.history.status', value);
  DateFilter get _dateFilter => recall('sales.history.period', const DateFilter.preset(DatePreset.thisMonth));
  set _dateFilter(DateFilter value) => remember('sales.history.period', value);
  String get _query => recall('sales.history.query', '');
  set _query(String value) => remember('sales.history.query', value);

  List<Sale> get _filtered => _sales.where((s) {
    if (_typeFilter   != null && s.type   != _typeFilter)   return false;
    if (_statusFilter != null && s.status != _statusFilter) return false;
    return matchesSaleQuery(s, _query);
  }).toList();

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Charge les ventes de la période filtrée ; la période est appliquée par la base.
  void _load() {
    final bounds = _dateFilter.bounds();
    context.read<SaleBloc>().add(LoadSalesRequested(from: bounds?.$1, to: bounds?.$2));
  }

  void _changeDateFilter(DateFilter filter) {
    setState(() {
      _dateFilter = filter;
      _selectedSale = null;
    });
    _load();
  }

  // Les lignes de la vente sont déjà chargées avec l'historique.
  void _selectSale(Sale sale) => setState(() => _selectedSale = sale);

  void _closePanel() => setState(() => _selectedSale = null);

  @override
  Widget build(BuildContext context) {
    return BlocListener<SaleBloc, SaleState>(
      listener: (context, state) {
        if (state is SaleLoaded) {
          setState(() {
            _sales = state.sales;
            _salesLoading = false;
            _salesError = null;
            _isExporting  = false;
          });
        } else if (state is SaleLoading || state is SaleInitial) {
          setState(() {
            _salesLoading = true;
            _salesError = null;
          });
        } else if (state is SaleFailure && _salesLoading) {
          // Échec du chargement ; un autre échec (impression) est signalé par l'écran des ventes.
          setState(() {
            _salesLoading = false;
            _salesError = state.message;
          });
        } else if (state is SaleExporting) {
          setState(() => _isExporting = true);
        } else if (state is SaleExported) {
          setState(() => _isExporting = false);
          context.showSnackBar(AppTexts.exportSuccess, type: SnackBarType.success);
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: AppSpacing.lg),
            _buildFilters(),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildTable()),
                  if (_selectedSale != null) const SizedBox(width: AppSpacing.xl),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    child: _selectedSale == null
                        ? const SizedBox.shrink()
                        : SizedBox(
                            width: 460,
                            child: SaleDetailPanel(sale: _selectedSale!, onClose: _closePanel),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Nombre de ventes filtrées, montant vendu (ventes et crédits) et montant remboursé.
  String _summary() {
    final sales = _filtered;
    int sum(bool refund) =>
        sales.where((s) => (s.type == SaleType.refund) == refund).fold<int>(0, (total, s) => total + s.total);
    final refunded = sum(true);
    return [
      AppTexts.saleHistoryCount(sales.length),
      AppTexts.saleHistorySold(Convert.numberToDisplay(sum(false))),
      if (refunded > 0) AppTexts.saleHistoryRefunded(Convert.numberToDisplay(refunded)),
    ].join(' · ');
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppTexts.saleHistory, style: AppTextStyles.h1),
            const SizedBox(height: AppSpacing.xs),
            Text(_salesLoading ? '' : _summary(), style: AppTextStyles.bodySm),
          ],
        ),
        const Spacer(),
        OutlinedButton.icon(
          onPressed: (!_isExporting && !_salesLoading && _filtered.isNotEmpty)
              ? () => context.read<SaleBloc>().add(ExportSaleProductSummaryRequested(_filtered))
              : null,
          icon: const Icon(Icons.bar_chart_rounded, size: 16),
          label: const Text(AppTexts.saleExportProducts),
        ),
        const SizedBox(width: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: (!_isExporting && !_salesLoading && _filtered.isNotEmpty)
              ? () => context.read<SaleBloc>().add(ExportSalesRequested(_filtered))
              : null,
          icon: _isExporting
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 1.5),
                )
              : const Icon(Icons.download_rounded, size: 16),
          label: const Text(AppTexts.export),
        ),
        const SizedBox(width: AppSpacing.sm),
        AppRefreshButton(
          onTap: () {
            _closePanel();
            _load();
          },
        ),
      ],
    );
  }

  Widget _buildTable() {
    return AppTable<Sale>(
      isLoading: _salesLoading,
      error: _salesError,
      onRetry: _load,
      items: _filtered,
      selectedItem: _selectedSale,
      itemKey: (s) => s.id,
      emptyIcon: Icons.receipt_long_outlined,
      emptyTitle: AppTexts.noData,
      // Ventes de la période masquées par la recherche ou les filtres de type et de statut.
      isFiltered: _sales.isNotEmpty && (_query.isNotEmpty || _typeFilter != null || _statusFilter != null),
      // Le bouton efface les filtres de type et de statut (la recherche a son propre champ).
      onClearFilters: _typeFilter != null || _statusFilter != null
          ? () => setState(() {
              _typeFilter = null;
              _statusFilter = null;
            })
          : null,
      rowHeight: 52,
      onRowTap: _selectSale,
      columns: [
        AppTableColumn(
          label: AppTexts.saleDate,
          width: const AppColumnWidth.intrinsic(),
          sortKey: (s) => s.createdAt,
          cellBuilder: (s) => Text(_formatDate(s.createdAt), style: AppTextStyles.body),
        ),
        AppTableColumn(
          label: AppTexts.saleTotal,
          width: const AppColumnWidth.intrinsic(min: 80, max: 160),
          alignment: Alignment.centerRight,
          sortKey: (s) => s.total,
          cellBuilder: (s) => Text(Convert.numberToDisplay(s.total), style: AppTextStyles.amount),
        ),
        AppTableColumn(
          label: AppTexts.saleType,
          width: const AppColumnWidth.intrinsic(),
          cellBuilder: (s) => SaleTypeBadge(type: s.type),
        ),
        AppTableColumn(
          label: AppTexts.saleStatus,
          width: const AppColumnWidth.intrinsic(),
          cellBuilder: (s) => SaleStatusBadge(status: s.status),
        ),
        AppTableColumn(
          label: AppTexts.saleItemsCount,
          width: const AppColumnWidth.intrinsic(),
          cellBuilder: (s) => _ItemsCountBadge(count: s.items?.length),
        ),
        AppTableColumn(
          label: AppTexts.saleUser,
          flex: 2,
          cellBuilder: (s) => Text(s.userName ?? '', style: AppTextStyles.body, overflow: TextOverflow.ellipsis),
        ),
        AppTableColumn(
          label: AppTexts.saleClient,
          flex: 3,
          cellBuilder: (s) => s.client != null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.client!.name, style: AppTextStyles.body, overflow: TextOverflow.ellipsis),
                    if (s.client!.phone != null)
                      Text(s.client!.phone!, style: AppTextStyles.bodySm, overflow: TextOverflow.ellipsis),
                  ],
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildFilters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            AppFilterChip(
              label: AppTexts.saleCaisse,
              active: _typeFilter == SaleType.sale,
              color: AppColors.accent,
              bg: AppColors.accentSoft,
              onTap: () => setState(() =>
                  _typeFilter = _typeFilter == SaleType.sale ? null : SaleType.sale),
            ),
            AppFilterChip(
              label: AppTexts.saleCredit,
              active: _typeFilter == SaleType.credit,
              color: AppColors.warning,
              bg: AppColors.warningSoft,
              onTap: () => setState(() =>
                  _typeFilter = _typeFilter == SaleType.credit ? null : SaleType.credit),
            ),
            AppFilterChip(
              label: AppTexts.saleRefund,
              active: _typeFilter == SaleType.refund,
              color: AppColors.danger,
              bg: AppColors.dangerSoft,
              onTap: () => setState(() =>
                  _typeFilter = _typeFilter == SaleType.refund ? null : SaleType.refund),
            ),
            AppFilterChip(
              label: AppTexts.saleCompleted,
              active: _statusFilter == SaleStatus.completed,
              color: AppColors.success,
              bg: AppColors.successSoft,
              onTap: () => setState(() =>
                  _statusFilter = _statusFilter == SaleStatus.completed ? null : SaleStatus.completed),
            ),
            AppFilterChip(
              label: AppTexts.saleDeferred,
              active: _statusFilter == SaleStatus.deferred,
              color: AppColors.warning,
              bg: AppColors.warningSoft,
              onTap: () => setState(() =>
                  _statusFilter = _statusFilter == SaleStatus.deferred ? null : SaleStatus.deferred),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(child: AppDateFilterBar(value: _dateFilter, onChanged: _changeDateFilter)),
            const SizedBox(width: AppSpacing.md),
            AppSearchField(query: _query, onChanged: (q) => setState(() => _query = q)),
          ],
        ),
      ],
    );
  }

  static String _formatDate(DateTime dt) => DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(dt);
}

/// Recherche dans l'historique : nom ou téléphone du client, nom d'un article, ou montant (chiffres
/// contenus dans le total, espaces ignorés).
@visibleForTesting
bool matchesSaleQuery(Sale sale, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  final digits = q.replaceAll(RegExp(r'\s'), '');
  if (RegExp(r'^\d+$').hasMatch(digits) && sale.total.toString().contains(digits)) return true;
  final client = sale.client;
  if (client != null && (client.name.toLowerCase().contains(q) || (client.phone?.contains(q) ?? false))) return true;
  return sale.items?.any((i) => i.productName.toLowerCase().contains(q)) ?? false;
}

// ─────────────────────────────────────────────
//  ITEMS COUNT BADGE
// ─────────────────────────────────────────────

class _ItemsCountBadge extends StatelessWidget {
  const _ItemsCountBadge({required this.count});

  final int? count;

  @override
  Widget build(BuildContext context) {
    if (count == null) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
        decoration: BoxDecoration(color: AppColors.bgElevated, borderRadius: BorderRadius.circular(AppRadius.sm)),
        child: Text(
          '$count',
          style: AppTextStyles.captionMedium.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

