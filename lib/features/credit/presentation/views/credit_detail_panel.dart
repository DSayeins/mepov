part of 'credit_screen.dart';

// ─────────────────────────────────────────────
//  CREDIT DETAIL PANEL
// ─────────────────────────────────────────────

class _CreditDetailPanel extends StatelessWidget {
  const _CreditDetailPanel({required this.client, required this.onClose});

  final Client client;
  final VoidCallback onClose;

  int get _total => client.sales?.fold<int>(0, (s, sale) => s + sale.total) ?? 0;
  int get _paid => client.sales?.fold<int>(0, (s, sale) => s + sale.paidAmount) ?? 0;
  int get _remaining => _total - _paid;
  double get _progress => _total > 0 ? _paid / _total : 0.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        border: Border(left: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          const Divider(height: 1),
          Expanded(child: _buildSaleList()),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.md, AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(client.name, style: AppTextStyles.h3),
                if (client.phone != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Icon(Icons.phone_outlined, size: 12, color: AppColors.textMuted),
                      const SizedBox(width: 4),
                      Text(client.phone!, style: AppTextStyles.bodySm),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                _buildStatsCard(),
              ],
            ),
          ),
          AppTableAction(
            icon: Icons.download_outlined,
            hoverColor: AppColors.accent,
            tooltip: AppTexts.export,
            onTap: () => context.read<CreditBloc>().add(ExportCreditsRequested(client)),
          ),
          AppTableAction(
            icon: Icons.close_rounded,
            hoverColor: AppColors.textMuted,
            tooltip: AppTexts.close,
            onTap: onClose,
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.bgElevated,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _PanelStat(label: AppTexts.saleTotal, value: _total, color: AppColors.textPrimary),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: _PanelStat(label: AppTexts.creditPaid, value: _paid, color: AppColors.success),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: _PanelStat(label: AppTexts.creditRemain, value: _remaining, color: AppColors.warning),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xs),
            child: LinearProgressIndicator(
              value: _progress,
              minHeight: 5,
              backgroundColor: AppColors.warningSoft,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.success),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${(_progress * 100).toStringAsFixed(0)} % réglé',
            style: AppTextStyles.captionMedium.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildSaleList() {
    final sales = client.sales;
    if (sales == null) return const Center(child: CircularProgressIndicator(semanticsLabel: AppTexts.loading));
    if (sales.isEmpty) return Center(child: Text(AppTexts.noData, style: AppTextStyles.bodySm));
    return Column(
      children: [
        _buildListHeader(),
        const Divider(height: 1),
        Expanded(
          child: ListView.separated(
            itemCount: sales.length,
            separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.divider),
            itemBuilder: (_, i) => _CreditSaleRow(sale: sales[i]),
          ),
        ),
      ],
    );
  }

  Widget _buildListHeader() {
    final style = AppTextStyles.columnLabel.copyWith(fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.8);
    return Container(
      height: 36,
      color: AppColors.bgElevated,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Row(
        children: [
          const SizedBox(width: 20 + AppSpacing.xs),
          Expanded(flex: 3, child: Text(AppTexts.creditDate.toUpperCase(), style: style)),
          SizedBox(
            width: 80,
            child: Text(AppTexts.saleTotal.toUpperCase(), style: style, textAlign: TextAlign.right),
          ),
          SizedBox(
            width: 80,
            child: Text(AppTexts.creditRemain.toUpperCase(), style: style, textAlign: TextAlign.right),
          ),
          SizedBox(
            width: 80,
            child: Text(AppTexts.saleStatus.toUpperCase(), style: style, textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  PANEL STAT
// ─────────────────────────────────────────────

class _PanelStat extends StatelessWidget {
  const _PanelStat({required this.label, required this.value, required this.color});

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: AppTextStyles.columnLabel.copyWith(fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 0.6),
        ),
        const SizedBox(height: 2),
        Text(Convert.numberToDisplay(value), style: AppTextStyles.amount.copyWith(color: color)),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  CREDIT SALE ROW
// ─────────────────────────────────────────────

class _CreditSaleRow extends StatefulWidget {
  const _CreditSaleRow({required this.sale});

  final Sale sale;

  @override
  State<_CreditSaleRow> createState() => _CreditSaleRowState();
}

class _CreditSaleRowState extends State<_CreditSaleRow> {
  bool _expanded = false;

  bool get _hasItems => widget.sale.items != null && widget.sale.items!.isNotEmpty;
  bool get _hasPayments => widget.sale.payments != null && widget.sale.payments!.isNotEmpty;
  bool get _hasDetails => _hasItems || _hasPayments;

  @override
  Widget build(BuildContext context) {
    return Column(children: [_buildHeader(), if (_expanded && _hasDetails) _buildExpandedSection()]);
  }

  Widget _buildHeader() {
    return Semantics(
      // Lecteur d'écran : la ligne, et si son détail est ouvert.
      container: true,
      button: _hasDetails,
      expanded: _hasDetails ? _expanded : null,
      child: MouseRegion(
        cursor: _hasDetails ? SystemMouseCursors.click : MouseCursor.defer,
        child: GestureDetector(
          onTap: _hasDetails ? () => setState(() => _expanded = !_expanded) : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.sm),
            child: Row(
              children: [
                SizedBox(
                  width: 20,
                  child: _hasDetails
                      ? Icon(
                          _expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                          size: 16,
                          color: AppColors.textMuted,
                        )
                      : const SizedBox.shrink(),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [Text(_formatDate(widget.sale.createdAt), style: AppTextStyles.body)],
                  ),
                ),
                SizedBox(
                  width: 80,
                  child: Text(
                    Convert.numberToDisplay(widget.sale.total),
                    style: AppTextStyles.amountXs,
                    textAlign: TextAlign.right,
                  ),
                ),
                SizedBox(
                  width: 80,
                  child: Text(
                    Convert.numberToDisplay(widget.sale.remainingAmount),
                    style: AppTextStyles.amountXs.copyWith(
                      color: widget.sale.remainingAmount > 0 ? AppColors.warning : AppColors.success,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
                SizedBox(
                  width: 80,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: _StatusBadge(status: widget.sale.status),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExpandedSection() {
    final margin = const EdgeInsets.only(
      left: AppSpacing.xl + 24 + AppSpacing.xs,
      right: AppSpacing.xl,
      bottom: AppSpacing.sm,
    );
    final decoration = BoxDecoration(
      color: AppColors.bgElevated,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      border: Border.all(color: AppColors.border),
    );

    return Column(
      children: [
        if (_hasItems)
          _buildSubSection(
            margin: margin,
            decoration: decoration,
            children: widget.sale.items!
                .asMap()
                .entries
                .map(
                  (e) => _SubRow(
                    last: e.key == widget.sale.items!.length - 1,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            e.value.productName,
                            style: AppTextStyles.bodySm,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text('×${e.value.quantity}', style: AppTextStyles.bodySm),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          Convert.numberToDisplay(e.value.subtotal),
                          style: AppTextStyles.bodySm.copyWith(color: AppColors.accent, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        if (_hasPayments)
          _buildSubSection(
            margin: margin,
            decoration: decoration,
            children: widget.sale.payments!
                .asMap()
                .entries
                .map(
                  (e) => _SubRow(
                    last: e.key == widget.sale.payments!.length - 1,
                    child: Row(
                      children: [
                        Expanded(child: Text(_methodLabel(e.value.paymentMethod), style: AppTextStyles.bodySm)),
                        Text(
                          _formatDate(e.value.createdAt),
                          style: AppTextStyles.bodySm.copyWith(color: AppColors.textMuted),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          Convert.numberToDisplay(e.value.amount),
                          style: AppTextStyles.bodySm.copyWith(color: AppColors.success, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }

  Widget _buildSubSection({
    required EdgeInsets margin,
    required BoxDecoration decoration,
    required List<Widget> children,
  }) {
    return Container(
      margin: margin,
      decoration: decoration,
      child: Column(children: children),
    );
  }

  static String _methodLabel(PaymentMethod m) => switch (m) {
    PaymentMethod.cash => AppTexts.saleCash,
    PaymentMethod.card => AppTexts.saleCard,
    PaymentMethod.nita => AppTexts.saleNita,
    PaymentMethod.amana => AppTexts.saleAmana,
    PaymentMethod.wave => AppTexts.saleWave,
  };

  static String _formatDate(DateTime dt) => DateFormat('dd/MM/yyyy', 'fr_FR').format(dt);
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.sm)),
      child: Text(
        label,
        style: AppTextStyles.captionMedium.copyWith(fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  SUB ROW
// ─────────────────────────────────────────────

class _SubRow extends StatelessWidget {
  const _SubRow({required this.child, required this.last});

  final Widget child;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          child: child,
        ),
        if (!last) const Divider(height: 1, color: AppColors.divider),
      ],
    );
  }
}
