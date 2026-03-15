import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mepov/cores/themes/app_theme.dart';
import 'package:mepov/features/transaction_history/view/bloc/transaction_history_bloc.dart';

// ─────────────────────────────────────────────
//  TRANSACTION HISTORY SEARCH VIEW
// ─────────────────────────────────────────────

class TransactionHistorySearchView extends StatefulWidget {
  const TransactionHistorySearchView({super.key});

  @override
  State<TransactionHistorySearchView> createState() => _TransactionHistorySearchViewState();
}

class _TransactionHistorySearchViewState extends State<TransactionHistorySearchView> {
  static const _types = ['Tous', 'Vente', 'Crédit'];
  String _selected = 'Tous';
  DateTime? _date;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && mounted) {
      setState(() => _date = picked);
      context.read<TransactionHistoryBloc>().add(TransactionHistoryFilterByDate(picked));
    }
  }

  void _clearDate() {
    setState(() => _date = null);
    context.read<TransactionHistoryBloc>().add(const TransactionHistoryInit());
  }

  void _selectType(String type) {
    setState(() => _selected = type);
    if (type == 'Tous') {
      context.read<TransactionHistoryBloc>().add(const TransactionHistoryInit());
    } else {
      context.read<TransactionHistoryBloc>().add(TransactionHistoryFilterByType(type.toLowerCase()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        children: [
          for (final type in _types)
            _FilterChip(
              label: type,
              selected: _selected == type,
              onTap: () => _selectType(type),
            ),
          const Spacer(),
          _DateButton(date: _date, onPick: _pickDate, onClear: _clearDate),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  FILTER CHIP
// ─────────────────────────────────────────────

class _FilterChip extends StatefulWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_FilterChip> createState() => _FilterChipState();
}

class _FilterChipState extends State<_FilterChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            decoration: BoxDecoration(
              color: widget.selected
                  ? AppColors.accentSoft
                  : _hovered
                  ? AppColors.bgHover
                  : AppColors.bgElevated,
              borderRadius: BorderRadius.circular(AppRadius.full),
              border: Border.all(
                color: widget.selected
                    ? AppColors.accent.withValues(alpha: 0.4)
                    : AppColors.borderStrong,
              ),
            ),
            child: Text(
              widget.label,
              style: AppTextStyles.badge.copyWith(
                color: widget.selected ? AppColors.accent : AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  DATE BUTTON
// ─────────────────────────────────────────────

class _DateButton extends StatefulWidget {
  const _DateButton({required this.date, required this.onPick, required this.onClear});
  final DateTime? date;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  State<_DateButton> createState() => _DateButtonState();
}

class _DateButtonState extends State<_DateButton> {
  bool _hovered = false;

  String _format(DateTime d) {
    const months = ['Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin', 'Juil', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final hasDate = widget.date != null;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onPick,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: hasDate
                ? AppColors.accentSoft
                : _hovered
                ? AppColors.bgHover
                : AppColors.bgElevated,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(
              color: hasDate ? AppColors.accent.withValues(alpha: 0.4) : AppColors.borderStrong,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                FontAwesomeIcons.calendarDay,
                size: 12,
                color: hasDate ? AppColors.accent : AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                hasDate ? _format(widget.date!) : 'Filtrer par date',
                style: AppTextStyles.badge.copyWith(
                  color: hasDate ? AppColors.accent : AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              if (hasDate) ...[
                const SizedBox(width: AppSpacing.sm),
                GestureDetector(
                  onTap: widget.onClear,
                  child: const Icon(Icons.close, size: 13, color: AppColors.textMuted),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
