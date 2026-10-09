import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart' show DateTimeRange;
import 'package:intl/intl.dart';
import 'package:mepov/cores/enums/date_preset.dart';
import 'package:mepov/cores/helpers/date_bounds.dart';

/// Filtre de date : aucun, un préréglage, ou une plage personnalisée
/// dont les jours de début et de fin sont inclus.
class DateFilter extends Equatable {
  const DateFilter.none() : preset = null, customRange = null;

  const DateFilter.preset(DatePreset this.preset) : customRange = null;

  const DateFilter.custom(DateTimeRange this.customRange) : preset = null;

  final DatePreset? preset;
  final DateTimeRange? customRange;

  bool get isActive => preset != null || customRange != null;

  static final _dayFmt = DateFormat('dd/MM/yyyy', 'fr_FR');

  /// Libellé affiché : le préréglage, les jours de la plage, ou null sans filtre.
  String? get label {
    if (preset case final p?) return p.label;
    if (customRange case final r?) return '${_dayFmt.format(r.start)} – ${_dayFmt.format(r.end)}';
    return null;
  }

  /// Bornes de la période (début inclus, fin exclue), null sans filtre.
  (DateTime, DateTime)? bounds({DateTime? now}) {
    if (preset case final p?) return p.range(now: now);
    if (customRange case final r?) return DateBounds.ofDays(r.start, r.end);
    return null;
  }

  /// [date] appartient à la période ; toujours vrai sans filtre.
  bool contains(DateTime date, {DateTime? now}) {
    final b = bounds(now: now);
    return b == null || (!date.isBefore(b.$1) && date.isBefore(b.$2));
  }

  /// Sélectionne [p], ou désactive le filtre si [p] est déjà le préréglage actif.
  DateFilter toggle(DatePreset p) => preset == p ? const DateFilter.none() : DateFilter.preset(p);

  @override
  List<Object?> get props => [preset, customRange];
}
