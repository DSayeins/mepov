import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/enums/date_preset.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/date_filter.dart';
import 'package:mepov/cores/themes/app_spacing.dart';
import 'package:mepov/cores/widgets/app_filter_chip.dart';

final _dayFmt = DateFormat('dd/MM/yyyy', 'fr_FR');

/// Filtres de date : préréglages et plage personnalisée.
/// Un clic sur le préréglage actif le désactive ; la plage s'efface avec sa croix.
class AppDateFilterBar extends StatelessWidget {
  const AppDateFilterBar({super.key, required this.value, required this.onChanged});

  final DateFilter value;
  final ValueChanged<DateFilter> onChanged;

  Future<void> _pickCustomRange(BuildContext context) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: value.customRange,
      helpText: AppTexts.dateRangePickerHelp,
    );
    if (picked != null) onChanged(DateFilter.custom(picked));
  }

  @override
  Widget build(BuildContext context) {
    final range = value.customRange;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        for (final preset in DatePreset.values)
          AppFilterChip(
            label: preset.label,
            active: value.preset == preset,
            onTap: () => onChanged(value.toggle(preset)),
          ),
        AppFilterChip(
          label: range == null ? AppTexts.dateCustom : '${_dayFmt.format(range.start)} – ${_dayFmt.format(range.end)}',
          active: range != null,
          icon: Icons.date_range_rounded,
          onTap: () => _pickCustomRange(context),
          onClear: range == null ? null : () => onChanged(const DateFilter.none()),
        ),
      ],
    );
  }
}
