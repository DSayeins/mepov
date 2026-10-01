import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/di/service_locator.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/cores/themes/app_colors.dart';
import 'package:mepov/cores/themes/app_radius.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/themes/app_text_styles.dart';
import 'package:mepov/cores/widgets/app_refresh_button.dart';
import 'package:mepov/cores/widgets/app_snack_bar.dart';
import 'package:mepov/features/cashier/presentation/bloc/cashier_bloc.dart';
import 'package:mepov/features/cashier/presentation/views/cashier_detail_panel.dart';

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
      create: (_) => sl<CashierBloc>()..add(const LoadCashierRequested()),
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
  _DatePreset? _datePreset;
  CashierEntry? _selected;

  /// Recharge la période choisie ; le filtre est appliqué en SQL.
  void _load() {
    final range = _datePreset?.range;
    context.read<CashierBloc>().add(LoadCashierRequested(from: range?.$1, to: range?.$2));
  }

  void _selectPreset(_DatePreset preset) {
    setState(() => _datePreset = _datePreset == preset ? null : preset);
    _load();
  }

  void _selectEntry(CashierEntry entry) =>
      setState(() => _selected = _selected?.id == entry.id ? null : entry);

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
      listener: (context, state) {
        if (state is CashierFailure) {
          context.showSnackBar(state.message, type: SnackBarType.error);
        } else if (state is CashierExportFailure) {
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
            _buildHeader(),
            const SizedBox(height: AppSpacing.lg),
            _buildFilters(),
            const SizedBox(height: AppSpacing.lg),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppTexts.cashierTitle, style: AppTextStyles.h1),
            const SizedBox(height: AppSpacing.xs),
            BlocBuilder<CashierBloc, CashierState>(
              buildWhen: (_, curr) => curr is CashierLoaded || curr is CashierLoading,
              builder: (context, state) {
                if (state is! CashierLoaded) return const SizedBox.shrink();
                final count = state.entries.length;
                return Text(
                  '$count ${count > 1 ? AppTexts.cashierDayMany : AppTexts.cashierDayOne}',
                  style: AppTextStyles.bodySm,
                );
              },
            ),
          ],
        ),
        const Spacer(),
        BlocBuilder<CashierBloc, CashierState>(
          buildWhen: (_, curr) =>
              curr is CashierLoaded ||
              curr is CashierExporting ||
              curr is CashierExported ||
              curr is CashierExportFailure ||
              curr is CashierFailure,
          builder: (context, state) {
            final entries = switch (state) {
              CashierLoaded(:final entries) => entries,
              CashierExporting(:final entries) => entries,
              CashierExported(:final entries) => entries,
              CashierExportFailure(:final entries) => entries,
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
        ),
        const SizedBox(width: AppSpacing.sm),
        AppRefreshButton(onTap: _load),
      ],
    );
  }

  Widget _buildFilters() {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: _DatePreset.values
          .map(
            (preset) => _FilterChip(
              label: preset.label,
              active: _datePreset == preset,
              onTap: () => _selectPreset(preset),
            ),
          )
          .toList(),
    );
  }

  Widget _buildBody() {
    return BlocBuilder<CashierBloc, CashierState>(
      buildWhen: (_, curr) => curr is CashierLoading || curr is CashierInitial || curr is CashierLoaded,
      builder: (context, state) {
        final isLoading = state is CashierLoading || state is CashierInitial;
        final entries = state is CashierLoaded ? state.entries : <CashierEntry>[];

        if (isLoading) return const Center(child: CircularProgressIndicator());

        if (entries.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.bgElevated,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: const SizedBox(
                    width: 56,
                    height: 56,
                    child: Icon(Icons.account_balance_wallet_outlined, size: 24, color: AppColors.textMuted),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(AppTexts.cashierEmptyTitle, style: AppTextStyles.h3),
                const SizedBox(height: AppSpacing.sm),
                Text(AppTexts.cashierEmptySubtitle, style: AppTextStyles.bodySm),
              ],
            ),
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ListView.separated(
                itemCount: entries.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                itemBuilder: (_, i) => _CashierCard(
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
      },
    );
  }
}

// ─────────────────────────────────────────────
//  DATE PRESET
// ─────────────────────────────────────────────

enum _DatePreset { thisWeek, thisMonth, thisYear }

extension _DatePresetX on _DatePreset {
  String get label => switch (this) {
    _DatePreset.thisWeek  => AppTexts.dateThisWeek,
    _DatePreset.thisMonth => AppTexts.dateThisMonth,
    _DatePreset.thisYear  => AppTexts.dateThisYear,
  };

  (DateTime, DateTime) get range {
    final now   = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return switch (this) {
      _DatePreset.thisWeek  => (today.subtract(Duration(days: today.weekday - 1)), today.add(const Duration(days: 1))),
      _DatePreset.thisMonth => (DateTime(now.year, now.month), today.add(const Duration(days: 1))),
      _DatePreset.thisYear  => (DateTime(now.year), today.add(const Duration(days: 1))),
    };
  }
}

// ─────────────────────────────────────────────
//  FILTER CHIP
// ─────────────────────────────────────────────

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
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
            color: active ? AppColors.accentSoft : AppColors.bgElevated,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: active ? AppColors.accent.withValues(alpha: 0.4) : AppColors.border),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: active ? AppColors.accent : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  CASHIER CARD
// ─────────────────────────────────────────────

final _dateFmt = DateFormat('EEEE d MMMM yyyy', 'fr_FR');

class _CashierCard extends StatefulWidget {
  const _CashierCard({required this.entry, required this.selected, required this.onTap});

  final CashierEntry entry;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_CashierCard> createState() => _CashierCardState();
}

class _CashierCardState extends State<_CashierCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final e = widget.entry;
    final label = _dateFmt.format(e.createdAt);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.bgSurface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: widget.selected
                  ? AppColors.accent.withValues(alpha: 0.5)
                  : _hovered
                  ? AppColors.border.withValues(alpha: 0.8)
                  : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  label[0].toUpperCase() + label.substring(1),
                  style: AppTextStyles.bodyMedium,
                ),
              ),
              _Amount(label: AppTexts.cashierPayment, value: e.payment, color: AppColors.success),
              const SizedBox(width: AppSpacing.xl),
              _Amount(label: AppTexts.cashierExpense, value: e.expense, color: AppColors.danger),
              const SizedBox(width: AppSpacing.xl),
              _Amount(label: AppTexts.cashierRefund, value: e.refund, color: AppColors.warning),
              const SizedBox(width: AppSpacing.xl),
              _Amount(
                label: AppTexts.cashierTotal,
                value: e.net,
                color: e.net >= 0 ? AppColors.success : AppColors.danger,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Amount extends StatelessWidget {
  const _Amount({required this.label, required this.value, required this.color});

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 110,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(label, style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
          const SizedBox(height: 2),
          Text(
            value != 0 ? Convert.numberToDisplay(value) : '—',
            style: value != 0 ? AppTextStyles.amountXs.copyWith(color: color) : AppTextStyles.bodySm,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
