part of 'sale_screen.dart';

// ─────────────────────────────────────────────
//  SALE HISTORY VIEW
// ─────────────────────────────────────────────

class _SaleHistoryView extends StatefulWidget {
  const _SaleHistoryView();

  @override
  State<_SaleHistoryView> createState() => _SaleHistoryViewState();
}

class _SaleHistoryViewState extends State<_SaleHistoryView> {
  List<Sale> _sales = [];
  bool _salesLoading = true;
  bool _isExporting  = false;
  Sale? _selectedSale;
  SaleType?    _typeFilter;
  SaleStatus?  _statusFilter;
  _DatePreset? _datePreset;

  List<Sale> get _filtered => _sales.where((s) {
    if (_typeFilter   != null && s.type   != _typeFilter)   return false;
    if (_statusFilter != null && s.status != _statusFilter) return false;
    if (_datePreset   != null) {
      final range = _datePreset!.range;
      if (s.createdAt.isBefore(range.$1) || s.createdAt.isAfter(range.$2)) return false;
    }
    return true;
  }).toList();

  @override
  void initState() {
    super.initState();
    context.read<SaleBloc>().add(const LoadSalesRequested());
  }

  void _selectSale(Sale sale) {
    setState(() => _selectedSale = sale);
    context.read<SaleBloc>().add(LoadSaleItemsRequested(sale.id));
  }

  void _closePanel() => setState(() => _selectedSale = null);

  @override
  Widget build(BuildContext context) {
    return BlocListener<SaleBloc, SaleState>(
      listener: (context, state) {
        if (state is SaleLoaded) {
          setState(() {
            _sales = state.sales;
            _salesLoading = false;
            _isExporting  = false;
          });
        } else if (state is SaleLoading || state is SaleInitial) {
          setState(() => _salesLoading = true);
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
                            child: _SaleDetailPanel(sale: _selectedSale!, onClose: _closePanel),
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

  Widget _buildHeader(BuildContext context) {
    final count = _filtered.length;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppTexts.saleHistory, style: AppTextStyles.h1),
            const SizedBox(height: AppSpacing.xs),
            Text(_salesLoading ? '' : '$count vente${count > 1 ? "s" : ""}', style: AppTextStyles.bodySm),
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
            context.read<SaleBloc>().add(const LoadSalesRequested());
          },
        ),
      ],
    );
  }

  Widget _buildTable() {
    return AppTable<Sale>(
      isLoading: _salesLoading,
      items: _filtered,
      selectedItem: _selectedSale,
      emptyIcon: Icons.receipt_long_outlined,
      emptyTitle: AppTexts.noData,
      rowHeight: 52,
      onRowTap: _selectSale,
      columns: [
        AppTableColumn(
          label: AppTexts.saleDate,
          flex: 3,
          cellBuilder: (s) => Text(_formatDate(s.createdAt), style: AppTextStyles.body),
        ),
        AppTableColumn(
          label: AppTexts.saleTotal,
          flex: 2,
          cellBuilder: (s) => Text(Convert.numberToDisplay(s.total), style: AppTextStyles.amount),
        ),
        AppTableColumn(
          label: AppTexts.saleType,
          flex: 2,
          cellBuilder: (s) => _TypeBadge(type: s.type),
        ),
        AppTableColumn(
          label: AppTexts.saleStatus,
          flex: 2,
          cellBuilder: (s) => _StatusBadge(status: s.status),
        ),
        AppTableColumn(
          label: AppTexts.saleItemsCount,
          flex: 2,
          cellBuilder: (s) => _ItemsCountBadge(count: s.items?.length),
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
            _SaleFilterChip(
              label: AppTexts.saleCaisse,
              active: _typeFilter == SaleType.sale,
              color: AppColors.accent,
              bg: AppColors.accentSoft,
              onTap: () => setState(() =>
                  _typeFilter = _typeFilter == SaleType.sale ? null : SaleType.sale),
            ),
            _SaleFilterChip(
              label: AppTexts.saleCredit,
              active: _typeFilter == SaleType.credit,
              color: AppColors.warning,
              bg: AppColors.warningSoft,
              onTap: () => setState(() =>
                  _typeFilter = _typeFilter == SaleType.credit ? null : SaleType.credit),
            ),
            _SaleFilterChip(
              label: AppTexts.saleCompleted,
              active: _statusFilter == SaleStatus.completed,
              color: AppColors.success,
              bg: AppColors.successSoft,
              onTap: () => setState(() =>
                  _statusFilter = _statusFilter == SaleStatus.completed ? null : SaleStatus.completed),
            ),
            _SaleFilterChip(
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
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: _DatePreset.values.map((preset) => _SaleFilterChip(
            label: preset.label,
            active: _datePreset == preset,
            color: AppColors.textSecondary,
            bg: AppColors.bgElevated,
            onTap: () => setState(() =>
                _datePreset = _datePreset == preset ? null : preset),
          )).toList(),
        ),
      ],
    );
  }

  static String _formatDate(DateTime dt) => DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(dt);
}

// ─────────────────────────────────────────────
//  DATE PRESET
// ─────────────────────────────────────────────

enum _DatePreset { today, yesterday, thisWeek, thisMonth, thisYear }

extension _DatePresetX on _DatePreset {
  String get label => switch (this) {
    _DatePreset.today     => AppTexts.dateToday,
    _DatePreset.yesterday => AppTexts.dateYesterday,
    _DatePreset.thisWeek  => AppTexts.dateThisWeek,
    _DatePreset.thisMonth => AppTexts.dateThisMonth,
    _DatePreset.thisYear  => AppTexts.dateThisYear,
  };

  /// Retourne (début inclusif, fin inclusive) pour le filtre.
  (DateTime, DateTime) get range {
    final now  = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return switch (this) {
      _DatePreset.today     => (today, today.add(const Duration(days: 1))),
      _DatePreset.yesterday => (today.subtract(const Duration(days: 1)), today),
      _DatePreset.thisWeek  => (today.subtract(Duration(days: today.weekday - 1)),
                                today.add(const Duration(days: 1))),
      _DatePreset.thisMonth => (DateTime(now.year, now.month),
                                today.add(const Duration(days: 1))),
      _DatePreset.thisYear  => (DateTime(now.year),
                                today.add(const Duration(days: 1))),
    };
  }
}

// ─────────────────────────────────────────────
//  ITEMS COUNT BADGE
// ─────────────────────────────────────────────

// ─────────────────────────────────────────────
//  FILTER CHIP
// ─────────────────────────────────────────────

class _SaleFilterChip extends StatelessWidget {
  const _SaleFilterChip({
    required this.label,
    required this.active,
    required this.color,
    required this.bg,
    required this.onTap,
  });

  final String label;
  final bool active;
  final Color color;
  final Color bg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            color: active ? bg : AppColors.bgElevated,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: active ? color.withValues(alpha: 0.4) : AppColors.border),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: active ? color : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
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
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  STATUS BADGE
// ─────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final SaleStatus status;

  @override
  Widget build(BuildContext context) {
    final (String label, Color color, Color bg) = switch (status) {
      SaleStatus.completed => (AppTexts.saleCompleted, AppColors.success, AppColors.successSoft),
      SaleStatus.deferred => (AppTexts.saleDeferred, AppColors.warning, AppColors.warningSoft),
    };

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.sm)),
        child: Text(
          label,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  TYPE BADGE
// ─────────────────────────────────────────────

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.type});

  final SaleType type;

  @override
  Widget build(BuildContext context) {
    final (String label, Color color, Color bg) = switch (type) {
      SaleType.sale => (AppTexts.saleCaisse, AppColors.accent, AppColors.accentSoft),
      SaleType.credit => (AppTexts.saleCredit, AppColors.warning, AppColors.warningSoft),
    };

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.sm)),
        child: Text(
          label,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
        ),
      ),
    );
  }
}
