part of 'credit_screen.dart';

// ─────────────────────────────────────────────
//  CREDIT VIEW
// ─────────────────────────────────────────────

class _CreditView extends StatefulWidget {
  const _CreditView();

  @override
  State<_CreditView> createState() => _CreditViewState();
}

class _CreditViewState extends State<_CreditView> {
  List<Client> _clients = [];
  bool _loading = true;
  // Échec du chargement : affiché par la table avec « Réessayer » (sans lui, spinner sans fin).
  String? _error;
  Client? _selectedClient;

  int _total(Client c)     => c.sales?.fold<int>(0, (s, sale) => s + sale.total) ?? 0;
  int _paid(Client c)      => c.sales?.fold<int>(0, (s, sale) => s + sale.paidAmount) ?? 0;
  int _remaining(Client c) => _total(c) - _paid(c);

  int get _globalTotal     => _clients.fold(0, (s, c) => s + _total(c));
  int get _globalPaid      => _clients.fold(0, (s, c) => s + _paid(c));
  int get _globalRemaining => _clients.fold(0, (s, c) => s + _remaining(c));

  void _select(Client c) => setState(() => _selectedClient = c);
  void _closePanel()     => setState(() => _selectedClient = null);

  @override
  void initState() {
    super.initState();
    context.read<CreditBloc>().add(const LoadCreditsRequested());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CreditBloc, CreditState>(
      listener: (context, state) {
        if (state is CreditLoaded) {
          setState(() {
            _clients = state.clients;
            _loading = false;
            _error = null;
            if (_selectedClient != null) {
              _selectedClient = state.clients.where((c) => c.id == _selectedClient!.id).firstOrNull;
            }
          });
        } else if (state is CreditLoading || state is CreditInitial) {
          setState(() {
            _loading = true;
            _error = null;
          });
        } else if (state is CreditExported) {
          context.showSnackBar(AppTexts.exportSuccess, type: SnackBarType.success);
        } else if (state is CreditFailure) {
          context.showSnackBar(state.message, type: SnackBarType.error);
          if (_loading) {
            setState(() {
              _loading = false;
              _error = state.message;
            });
          }
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            if (!_loading && _clients.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              _buildSummaryBanner(),
            ],
            const SizedBox(height: AppSpacing.xl),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildTable()),
                  if (_selectedClient != null) const SizedBox(width: AppSpacing.xl),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    child: _selectedClient == null
                        ? const SizedBox.shrink()
                        : SizedBox(
                            width: 460,
                            child: _CreditDetailPanel(
                              client: _selectedClient!,
                              onClose: _closePanel,
                            ),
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

  Widget _buildHeader() {
    final count = _clients.length;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppTexts.creditTitle, style: AppTextStyles.h1),
            const SizedBox(height: AppSpacing.xs),
            Text(
              _loading ? '' : '$count client${count > 1 ? "s" : ""}',
              style: AppTextStyles.bodySm,
            ),
          ],
        ),
        const Spacer(),
        AppRefreshButton(
          onTap: () {
            _closePanel();
            context.read<CreditBloc>().add(const LoadCreditsRequested());
          },
        ),
      ],
    );
  }

  Widget _buildSummaryBanner() {
    return Row(
      children: [
        _SummaryTile(
          label: AppTexts.saleTotal,
          value: _globalTotal,
          color: AppColors.textPrimary,
          bg: AppColors.bgElevated,
        ),
        const SizedBox(width: AppSpacing.md),
        _SummaryTile(
          label: AppTexts.creditPaid,
          value: _globalPaid,
          color: AppColors.success,
          bg: AppColors.successSoft,
        ),
        const SizedBox(width: AppSpacing.md),
        _SummaryTile(
          label: AppTexts.creditRemain,
          value: _globalRemaining,
          color: AppColors.warning,
          bg: AppColors.warningSoft,
        ),
      ],
    );
  }

  Widget _buildTable() {
    return AppTable<Client>(
      isLoading: _loading,
      error: _error,
      onRetry: () => context.read<CreditBloc>().add(const LoadCreditsRequested()),
      items: _clients,
      selectedItem: _selectedClient,
      itemKey: (c) => c.id,
      emptyIcon: Icons.account_balance_wallet_outlined,
      emptyTitle: AppTexts.noData,
      rowHeight: 56,
      onRowTap: _select,
      actionsBuilder: (c) => [
        AppTableAction(
          icon: Icons.payments_outlined,
          hoverColor: AppColors.accent,
          tooltip: AppTexts.creditPayment,
          onTap: () => showPaymentDialog(
            context: context,
            client: c,
            onSuccess: () => context.read<CreditBloc>().add(const LoadCreditsRequested()),
          ),
        ),
      ],
      columns: [
        AppTableColumn(
          label: AppTexts.saleClient,
          flex: 3,
          cellBuilder: (c) => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(c.name, style: AppTextStyles.bodyMedium, overflow: TextOverflow.ellipsis),
              if (c.phone != null)
                Text(c.phone!, style: AppTextStyles.bodySm, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        AppTableColumn(
          label: AppTexts.creditCount,
          width: const AppColumnWidth.intrinsic(),
          cellBuilder: (c) => _CreditCountBadge(count: c.sales?.length),
        ),
        AppTableColumn(
          label: AppTexts.saleTotal,
          width: const AppColumnWidth.intrinsic(min: 80, max: 160),
          alignment: Alignment.centerRight,
          cellBuilder: (c) => Text(Convert.numberToDisplay(_total(c)), style: AppTextStyles.amount),
        ),
        AppTableColumn(
          label: AppTexts.creditPaid,
          width: const AppColumnWidth.intrinsic(min: 80, max: 160),
          alignment: Alignment.centerRight,
          cellBuilder: (c) => Text(
            Convert.numberToDisplay(_paid(c)),
            style: AppTextStyles.amount.copyWith(color: AppColors.success),
          ),
        ),
        AppTableColumn(
          label: AppTexts.creditRemain,
          flex: 2,
          cellBuilder: (c) => _RemainingCell(remaining: _remaining(c), total: _total(c)),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  SUMMARY TILE
// ─────────────────────────────────────────────

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
    required this.color,
    required this.bg,
  });

  final String label;
  final int value;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: AppTextStyles.columnLabel.copyWith(fontWeight: FontWeight.w700, color: color.withValues(alpha: 0.7), letterSpacing: 0.8),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(Convert.numberToDisplay(value), style: AppTextStyles.amount.copyWith(color: color)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  REMAINING CELL
// ─────────────────────────────────────────────

class _RemainingCell extends StatelessWidget {
  const _RemainingCell({required this.remaining, required this.total});

  final int remaining;
  final int total;

  @override
  Widget build(BuildContext context) {
    final progress = total > 0 ? (total - remaining) / total : 0.0;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          Convert.numberToDisplay(remaining),
          style: AppTextStyles.amount.copyWith(color: AppColors.warning),
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.xs),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 3,
            backgroundColor: AppColors.warningSoft,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.success),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  CREDIT COUNT BADGE
// ─────────────────────────────────────────────

class _CreditCountBadge extends StatelessWidget {
  const _CreditCountBadge({required this.count});

  final int? count;

  @override
  Widget build(BuildContext context) {
    if (count == null) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.warningSoft,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Text(
          '$count',
          style: AppTextStyles.captionMedium.copyWith(fontWeight: FontWeight.w600, color: AppColors.warning),
        ),
      ),
    );
  }
}
