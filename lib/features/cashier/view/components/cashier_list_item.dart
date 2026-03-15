import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/cashier.dart';

// ─────────────────────────────────────────────
//  CASHIER LIST ITEM  — v2
// ─────────────────────────────────────────────

class CashierListItem extends StatefulWidget {
  const CashierListItem({
    super.key,
    required this.cashier,
    required this.onViewExpenses,
    required this.onViewPayments,
    required this.onViewRefunds,
    this.isLoadingExpenses = false,
    this.isLoadingPayments = false,
    this.isLoadingRefunds = false,
  });

  final Cashier cashier;
  final VoidCallback onViewExpenses;
  final VoidCallback onViewPayments;
  final VoidCallback onViewRefunds;
  final bool isLoadingExpenses;
  final bool isLoadingPayments;
  final bool isLoadingRefunds;

  @override
  State<CashierListItem> createState() => _CashierListItemState();
}

class _CashierListItemState extends State<CashierListItem> with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  bool _hovered = false;
  late final AnimationController _ctrl;
  late final Animation<double> _expand;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 250));
    _expand = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _isExpanded = !_isExpanded);
    _isExpanded ? _ctrl.forward() : _ctrl.reverse();
  }

  bool get _isToday {
    final now = DateTime.now();
    final d = widget.cashier.date;
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }

  static const _monthsShort = [
    'JAN', 'FÉV', 'MAR', 'AVR', 'MAI', 'JUN',
    'JUL', 'AOÛ', 'SEP', 'OCT', 'NOV', 'DÉC',
  ];
  static const _monthsFull = [
    'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
    'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre',
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: _hovered ? AppColors.bgElevated : AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: _isToday
              ? AppColors.accent.withValues(alpha: 0.35)
              : _isExpanded
                  ? AppColors.borderStrong
                  : AppColors.border,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Barre latérale colorée ────────
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 3,
                color: _isToday
                    ? AppColors.accent
                    : _isExpanded
                        ? AppColors.accent.withValues(alpha: 0.35)
                        : Colors.transparent,
              ),
              // ── Contenu principal ─────────────
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildHeader(),
                    SizeTransition(
                      sizeFactor: _expand,
                      child: _buildDetails(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Header (cliquable entier) ──────────────

  Widget _buildHeader() {
    final d = widget.cashier.date;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: _toggle,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md + 2),
          child: Row(
            children: [
              _DateBlock(day: d.day, monthShort: _monthsShort[d.month - 1], isToday: _isToday),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: _buildInfo(d),
              ),
              const SizedBox(width: AppSpacing.lg),
              _buildStatRow(),
              const SizedBox(width: AppSpacing.lg),
              _ExpandChevron(isExpanded: _isExpanded),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfo(DateTime d) {
    final fullDate = '${d.day} ${_monthsFull[d.month - 1]} ${d.year}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Text(
              widget.cashier.number,
              style: AppTextStyles.bodyStrong.copyWith(fontSize: 14, letterSpacing: -0.2),
            ),
            if (_isToday) ...[
              const SizedBox(width: AppSpacing.sm),
              _TodayBadge(),
            ],
          ],
        ),
        const SizedBox(height: 3),
        Text(fullDate, style: AppTextStyles.bodySmall.copyWith(fontSize: 11)),
      ],
    );
  }

  Widget _buildStatRow() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _InlineStat(label: 'Recettes', value: widget.cashier.payment, color: AppColors.success),
        _StatSep(),
        _InlineStat(label: 'Dépenses', value: widget.cashier.expense, color: AppColors.warning),
        _StatSep(),
        _InlineStat(label: 'Solde', value: widget.cashier.total, color: AppColors.accent, highlight: true),
      ],
    );
  }

  // ── Section détails (expandable) ──────────

  Widget _buildDetails() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(height: 1, color: AppColors.border),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DÉTAILS DE LA SESSION',
                style: AppTextStyles.label.copyWith(fontSize: 10, letterSpacing: 0.8),
              ),
              const SizedBox(height: AppSpacing.md),

              _DetailDrillRow(
                icon: FontAwesomeIcons.coins,
                label: 'Paiements reçus',
                value: widget.cashier.payment,
                color: AppColors.success,
                onTap: widget.onViewPayments,
                isLoading: widget.isLoadingPayments,
              ),
              const SizedBox(height: AppSpacing.sm),
              _DetailDrillRow(
                icon: FontAwesomeIcons.handHoldingDollar,
                label: 'Dépenses',
                value: widget.cashier.expense,
                color: AppColors.warning,
                onTap: widget.onViewExpenses,
                isLoading: widget.isLoadingExpenses,
              ),
              const SizedBox(height: AppSpacing.sm),
              _DetailDrillRow(
                icon: FontAwesomeIcons.rotateLeft,
                label: 'Remboursements',
                value: widget.cashier.refund,
                color: AppColors.danger,
                onTap: widget.onViewRefunds,
                isLoading: widget.isLoadingRefunds,
              ),

              const SizedBox(height: AppSpacing.md),

              // ── Balance nette ──────────────────
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.accent.withValues(alpha: 0.12),
                      AppColors.accent.withValues(alpha: 0.04),
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.accent.withValues(alpha: 0.2)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(FontAwesomeIcons.sackDollar, size: 12, color: AppColors.accent),
                          const SizedBox(width: AppSpacing.sm),
                          const Text(
                            'Balance nette',
                            style: TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        Convert.intToCurrency(widget.cashier.total),
                        style: const TextStyle(
                          fontFamily: 'JetBrainsMono',
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  DATE BLOCK
// ─────────────────────────────────────────────

class _DateBlock extends StatelessWidget {
  const _DateBlock({required this.day, required this.monthShort, required this.isToday});

  final int day;
  final String monthShort;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isToday ? AppColors.accent.withValues(alpha: 0.1) : AppColors.bgElevated,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(
          color: isToday ? AppColors.accent.withValues(alpha: 0.3) : AppColors.border,
        ),
      ),
      child: SizedBox(
        width: 46,
        height: 50,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              day.toString().padLeft(2, '0'),
              style: TextStyle(
                fontFamily: 'JetBrainsMono',
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: isToday ? AppColors.accent : AppColors.textPrimary,
                height: 1,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 3),
            Text(
              monthShort,
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: isToday ? AppColors.accent.withValues(alpha: 0.75) : AppColors.textMuted,
                height: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  TODAY BADGE
// ─────────────────────────────────────────────

class _TodayBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        child: Text(
          "Aujourd'hui",
          style: TextStyle(
            fontFamily: 'Sora',
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: AppColors.success,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  INLINE STAT (header)
// ─────────────────────────────────────────────

class _InlineStat extends StatelessWidget {
  const _InlineStat({required this.label, required this.value, required this.color, this.highlight = false});

  final String label;
  final int value;
  final Color color;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            Convert.intToCurrency(value),
            style: TextStyle(
              fontFamily: 'JetBrainsMono',
              fontSize: highlight ? 14 : 12,
              fontWeight: FontWeight.w700,
              color: highlight ? color : AppColors.textPrimary,
              height: 1,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 10,
              fontWeight: highlight ? FontWeight.w600 : FontWeight.w400,
              color: highlight ? color.withValues(alpha: 0.7) : AppColors.textMuted,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatSep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: SizedBox(height: 28, child: VerticalDivider(width: 1, color: AppColors.border)),
    );
  }
}

// ─────────────────────────────────────────────
//  EXPAND CHEVRON
// ─────────────────────────────────────────────

class _ExpandChevron extends StatelessWidget {
  const _ExpandChevron({required this.isExpanded});
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: isExpanded ? AppColors.accent.withValues(alpha: 0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(
          color: isExpanded ? AppColors.accent.withValues(alpha: 0.25) : AppColors.border,
        ),
      ),
      child: Center(
        child: AnimatedRotation(
          turns: isExpanded ? 0.5 : 0,
          duration: const Duration(milliseconds: 200),
          child: Icon(
            FontAwesomeIcons.chevronDown,
            size: 11,
            color: isExpanded ? AppColors.accent : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  DETAIL DRILL ROW
//  Ligne de détail avec montant + bouton drill
// ─────────────────────────────────────────────

class _DetailDrillRow extends StatelessWidget {
  const _DetailDrillRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.onTap,
    this.isLoading = false,
  });

  final IconData icon;
  final String label;
  final int value;
  final Color color;
  final VoidCallback onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Icon box
        DecoratedBox(
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: SizedBox(
            width: 30,
            height: 30,
            child: Center(child: FaIcon(icon, size: 11, color: color)),
          ),
        ),
        const SizedBox(width: AppSpacing.md),

        // Label
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.body.copyWith(fontSize: 13, color: AppColors.textSecondary),
          ),
        ),

        // Amount
        Text(
          Convert.intToCurrency(value),
          style: TextStyle(
            fontFamily: 'JetBrainsMono',
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(width: AppSpacing.lg),

        // Drill button
        MouseRegion(
          cursor: isLoading ? SystemMouseCursors.basic : SystemMouseCursors.click,
          child: GestureDetector(
            onTap: isLoading ? null : onTap,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color.withValues(alpha: isLoading ? 0.04 : 0.07),
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(color: color.withValues(alpha: 0.2)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isLoading)
                      SizedBox(
                        width: 10,
                        height: 10,
                        child: CircularProgressIndicator(strokeWidth: 1.5, color: color),
                      )
                    else
                      Icon(FontAwesomeIcons.arrowUpRightFromSquare, size: 10, color: color.withValues(alpha: 0.8)),
                    const SizedBox(width: 5),
                    Text(
                      'Voir',
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: color.withValues(alpha: isLoading ? 0.45 : 0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
