import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:mepov/cores/models/cashier_entry.dart';

/// Une caisse de l'historique : ses opérations et, si elle est clôturée, l'instantané de sa clôture.
class CashRegister extends Equatable {
  const CashRegister({required this.entry, this.closure});

  /// Totaux et opérations de la période de la caisse.
  final CashierEntry entry;

  /// Clôture validée ; null pour la caisse en cours.
  final CashierClosure? closure;

  @override
  List<Object?> get props => [entry, closure];
}

/// Historique de l'écran Caisse : caisse en cours, caisses clôturées (les plus récentes d'abord),
/// puis jours d'avant la mise en service.
class CashierHistory extends Equatable {
  const CashierHistory({this.current, this.closed = const [], this.legacyDays = const []});

  /// Caisse en cours ; null si maintenant est hors de la période demandée.
  final CashRegister? current;

  /// Caisses clôturées dont la fin tombe dans la période.
  final List<CashRegister> closed;

  /// Jours antérieurs à la mise en service, comme avant la clôture de caisse.
  final List<CashierEntry> legacyDays;

  /// Toutes les lignes affichées, dans l'ordre de l'écran (récapitulatif et export).
  List<CashierEntry> get entries => [?current?.entry, for (final r in closed) r.entry, ...legacyDays];

  @override
  List<Object?> get props => [current, closed, legacyDays];
}
