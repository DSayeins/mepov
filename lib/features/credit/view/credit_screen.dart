import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/credit_data.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/cores/widgets/base_screen_layout.dart';
import 'package:mepov/cores/widgets/notification_mixin.dart';
import 'package:mepov/features/credit/view/bloc/credit_bloc.dart';
import 'package:mepov/features/credit/view/components/credit_payment_screen.dart';

// ─────────────────────────────────────────────
//  CREDIT FILTER
// ─────────────────────────────────────────────

enum _CreditFilter { all, nonSettled, active, settled }

// ─────────────────────────────────────────────
//  CREDIT SCREEN
// ─────────────────────────────────────────────

class CreditScreen extends StatefulWidget {
  const CreditScreen({super.key});

  @override
  State<CreditScreen> createState() => _CreditScreenState();
}

class _CreditScreenState extends State<CreditScreen> with NotificationMixin<CreditScreen> {
  bool _isExporting = false;
  List<CreditData> _lastCredits = [];
  _CreditFilter _activeFilter = _CreditFilter.all;
  final _searchController = TextEditingController();
  Timer? _debounce;

  List<CreditData> get _displayedCredits {
    if (_activeFilter == _CreditFilter.all) return _lastCredits;
    return _lastCredits.where((c) {
      final isSettled = c.remain == 0;
      final isOverdue = !isSettled && DateTime.now().difference(c.date).inDays > 30;
      return switch (_activeFilter) {
        _CreditFilter.nonSettled => !isSettled,
        _CreditFilter.active => !isSettled && !isOverdue,
        _CreditFilter.settled => isSettled,
        _CreditFilter.all => true,
      };
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    context.read<CreditBloc>().add(const CreditInit());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) context.read<CreditBloc>().add(CreditSearch(query));
    });
  }

  void _clearSearch() {
    _searchController.clear();
    context.read<CreditBloc>().add(const CreditSearch(''));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CreditBloc, CreditState>(
      buildWhen: (_, current) =>
          current is CreditInitial ||
          current is CreditLoading ||
          current is CreditLoaded ||
          current is CreditError,
      listener: (context, state) {
        if (state is CreditLoaded) _lastCredits = state.credits;
        if (state is CreditExporting) setState(() => _isExporting = true);
        if (state is CreditExported) {
          setState(() => _isExporting = false);
          showSuccess(AppTexts.exportSuccess);
        }
        if (state is CreditError) {
          setState(() => _isExporting = false);
          showError(state.message);
        }
        if (state is CreditPaymentAdded) showSuccess('Paiement enregistré');
      },
      builder: (context, state) {
        final isLoading = state is CreditLoading;
        final displayed = _displayedCredits;

        return BaseScreenLayout(
          header: ScreenHeader(
            title: AppTexts.creditTitle,
            subtitle: _buildSubtitle(displayed.length),
            icon: FontAwesomeIcons.handHoldingDollar,
            actions: [
              ActionButton(
                label: _isExporting ? 'Export...' : AppTexts.export,
                icon: FontAwesomeIcons.fileExport,
                size: ActionButtonSize.small,
                variant: ActionButtonVariant.outlined,
                isLoading: _isExporting,
                onPressed: _lastCredits.isNotEmpty && !_isExporting
                    ? () => context.read<CreditBloc>().add(CreditExport(_lastCredits))
                    : () {},
              ),
            ],
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Stats + Recherche (paddées) ────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_lastCredits.isNotEmpty) ...[
                      _CreditStatsBanner(
                        credits: _lastCredits,
                        activeFilter: _activeFilter,
                        onFilterChange: (f) => setState(() => _activeFilter = f),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    _CreditSearchBar(
                      controller: _searchController,
                      onChanged: _onSearch,
                      onClear: _clearSearch,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ),
              ),

              // ── Liste ──────────────────────────────────
              Expanded(
                child: ContentSwitcher<CreditData>(
                  data: displayed,
                  isLoading: isLoading,
                  error: state is CreditError ? state.message : null,
                  emptyIcon: FontAwesomeIcons.handHoldingDollar,
                  emptyMessage: 'Aucun crédit',
                  emptySubtitle: _activeFilter == _CreditFilter.all
                      ? 'Les crédits clients apparaîtront ici'
                      : 'Aucun crédit dans cette catégorie',
                  onRetry: () => context.read<CreditBloc>().add(const CreditRefresh()),
                  onBuildSuccess: (items) {
                    final sorted = [...items]..sort((a, b) {
                      final cmp = b.date.compareTo(a.date);
                      return cmp != 0 ? cmp : b.id.compareTo(a.id);
                    });
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.xl, AppSpacing.sm, AppSpacing.xl, AppSpacing.xl,
                      ),
                      itemCount: sorted.length,
                      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm + 2),
                      itemBuilder: (ctx, i) => _CreditListItem(credit: sorted[i]),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSubtitle(int count) => Text(
    '$count crédit${count > 1 ? 's' : ''}',
    style: const TextStyle(fontFamily: 'Sora', fontSize: 13, color: AppColors.textSecondary),
  );
}

// ─────────────────────────────────────────────
//  STATS BANNER
// ─────────────────────────────────────────────

class _CreditStatsBanner extends StatelessWidget {
  const _CreditStatsBanner({
    required this.credits,
    required this.activeFilter,
    required this.onFilterChange,
  });
  final List<CreditData> credits;
  final _CreditFilter activeFilter;
  final ValueChanged<_CreditFilter> onFilterChange;

  @override
  Widget build(BuildContext context) {
    final totalNet = credits.fold(0, (s, c) => s + c.net);
    final totalRemain = credits.fold(0, (s, c) => s + c.remain);
    final countActive = credits.where((c) => c.remain > 0).length;
    final countSettled = credits.where((c) => c.remain == 0).length;

    return Row(
      children: [
        Expanded(
          flex: 2,
          child: _KpiTile(
            icon: FontAwesomeIcons.sackDollar,
            label: 'Total accordé',
            value: Convert.intToCurrency(totalNet),
            color: AppColors.accent,
            isActive: activeFilter == _CreditFilter.all,
            onTap: () => onFilterChange(_CreditFilter.all),
          ),
        ),
        const SizedBox(width: AppSpacing.sm + 2),
        Expanded(
          flex: 2,
          child: _KpiTile(
            icon: FontAwesomeIcons.triangleExclamation,
            label: 'À percevoir',
            value: Convert.intToCurrency(totalRemain),
            color: AppColors.danger,
            highlight: true,
            isActive: activeFilter == _CreditFilter.nonSettled,
            onTap: () => onFilterChange(_CreditFilter.nonSettled),
          ),
        ),
        const SizedBox(width: AppSpacing.sm + 2),
        Expanded(
          child: _KpiTile(
            icon: FontAwesomeIcons.clockRotateLeft,
            label: 'En cours',
            value: '$countActive',
            color: AppColors.warning,
            isCount: true,
            isActive: activeFilter == _CreditFilter.active,
            onTap: () => onFilterChange(_CreditFilter.active),
          ),
        ),
        const SizedBox(width: AppSpacing.sm + 2),
        Expanded(
          child: _KpiTile(
            icon: FontAwesomeIcons.circleCheck,
            label: 'Soldés',
            value: '$countSettled',
            color: AppColors.success,
            isCount: true,
            isActive: activeFilter == _CreditFilter.settled,
            onTap: () => onFilterChange(_CreditFilter.settled),
          ),
        ),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.highlight = false,
    this.isCount = false,
    this.isActive = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final bool highlight;
  final bool isCount;
  final bool isActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: isActive
                ? color.withValues(alpha: 0.1)
                : highlight
                    ? color.withValues(alpha: 0.07)
                    : AppColors.bgSurface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: isActive
                  ? color.withValues(alpha: 0.4)
                  : highlight
                      ? color.withValues(alpha: 0.25)
                      : AppColors.border,
              width: isActive ? 1.5 : 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
            child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: SizedBox(
                width: 32,
                height: 32,
                child: Center(child: Icon(icon, size: 13, color: color)),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.label.copyWith(
                      fontSize: 10,
                      color: highlight ? color.withValues(alpha: 0.7) : AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(
                      fontFamily: isCount ? 'Sora' : 'JetBrainsMono',
                      fontSize: isCount ? 18 : (highlight ? 15 : 13),
                      fontWeight: FontWeight.w700,
                      color: highlight ? color : AppColors.textPrimary,
                      height: 1,
                      fontFeatures: isCount ? null : const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  SEARCH BAR
// ─────────────────────────────────────────────

class _CreditSearchBar extends StatefulWidget {
  const _CreditSearchBar({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  State<_CreditSearchBar> createState() => _CreditSearchBarState();
}

class _CreditSearchBarState extends State<_CreditSearchBar> {
  bool _focused = false;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChange);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChange);
    super.dispose();
  }

  void _onControllerChange() {
    final hasText = widget.controller.text.isNotEmpty;
    if (hasText != _hasText) setState(() => _hasText = hasText);
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (v) => setState(() => _focused = v),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
        decoration: BoxDecoration(
          color: AppColors.bgElevated,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: _focused ? AppColors.accent : AppColors.border,
            width: _focused ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              FontAwesomeIcons.magnifyingGlass,
              size: 14,
              color: _focused ? AppColors.accent : AppColors.textMuted,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: TextField(
                controller: widget.controller,
                style: AppTextStyles.bodyStrong.copyWith(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Rechercher par nom, téléphone...',
                  hintStyle: AppTextStyles.placeholder,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  isCollapsed: true,
                ),
                onChanged: widget.onChanged,
              ),
            ),
            if (_hasText)
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: widget.onClear,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.textMuted.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(FontAwesomeIcons.xmark, size: 11, color: AppColors.textMuted),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CREDIT LIST ITEM
// ─────────────────────────────────────────────

class _CreditListItem extends StatefulWidget {
  const _CreditListItem({required this.credit});
  final CreditData credit;

  @override
  State<_CreditListItem> createState() => _CreditListItemState();
}

class _CreditListItemState extends State<_CreditListItem> {
  bool _hovered = false;

  bool get _isSettled => widget.credit.remain == 0;
  bool get _isOverdue => !_isSettled && DateTime.now().difference(widget.credit.date).inDays > 30;

  Color get _statusColor => _isSettled
      ? AppColors.success
      : _isOverdue
          ? AppColors.danger
          : AppColors.warning;

  static const _months = [
    'jan', 'fév', 'mar', 'avr', 'mai', 'juin',
    'juil', 'aoû', 'sep', 'oct', 'nov', 'déc',
  ];

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => showDialog(
          context: context,
          builder: (_) => CreditPaymentScreen(credit: widget.credit),
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: _hovered ? AppColors.bgElevated : AppColors.bgSurface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: _isSettled
                  ? AppColors.border
                  : _statusColor.withValues(alpha: _isOverdue ? 0.35 : 0.2),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Barre latérale ──────────────
                  SizedBox(
                    width: 3,
                    child: ColoredBox(color: _statusColor),
                  ),
                  // ── Contenu ─────────────────────
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg, vertical: AppSpacing.md + 2,
                      ),
                      child: Row(
                        children: [
                          _buildAvatar(),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(child: _buildInfo()),
                          const SizedBox(width: AppSpacing.lg),
                          _buildStatusBlock(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    final parts = widget.credit.fullname.trim().split(' ');
    final initials = parts.length >= 2
        ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
        : parts.isNotEmpty && parts.first.isNotEmpty
            ? parts.first[0].toUpperCase()
            : '?';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: _statusColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: _statusColor.withValues(alpha: 0.22)),
      ),
      child: SizedBox(
        width: 40,
        height: 40,
        child: Center(
          child: Text(
            initials,
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: _statusColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfo() {
    final d = widget.credit.date;
    final dateStr = '${d.day} ${_months[d.month - 1]} ${d.year}';
    final days = DateTime.now().difference(d).inDays;
    final ageStr = days == 0
        ? "Aujourd'hui"
        : days == 1
            ? 'Hier'
            : 'Il y a $days j';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.credit.fullname,
          style: AppTextStyles.bodyStrong.copyWith(fontSize: 14, letterSpacing: -0.2),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 3),
        Row(
          children: [
            const Icon(FontAwesomeIcons.phone, size: 9, color: AppColors.textMuted),
            const SizedBox(width: 4),
            Text(widget.credit.phone, style: AppTextStyles.bodySmall.copyWith(fontSize: 11)),
            const SizedBox(width: AppSpacing.md),
            const Icon(FontAwesomeIcons.calendar, size: 9, color: AppColors.textMuted),
            const SizedBox(width: 4),
            Text(
              '$dateStr · $ageStr',
              style: AppTextStyles.bodySmall.copyWith(fontSize: 11),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusBlock() {
    final label = _isSettled ? 'SOLDÉ' : _isOverdue ? 'EN RETARD' : 'EN COURS';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Badge statut
        DecoratedBox(
          decoration: BoxDecoration(
            color: _statusColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: _statusColor,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
        const SizedBox(height: 5),
        // Montant restant
        Text(
          Convert.intToCurrency(widget.credit.remain),
          style: TextStyle(
            fontFamily: 'JetBrainsMono',
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: _isSettled ? AppColors.textMuted : _statusColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        // Net (sous le montant restant)
        Text(
          'net ${Convert.intToCurrency(widget.credit.net)}',
          style: AppTextStyles.bodySmall.copyWith(fontSize: 10),
        ),
      ],
    );
  }
}
