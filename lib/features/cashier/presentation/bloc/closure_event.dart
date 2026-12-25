part of 'closure_bloc.dart';

sealed class ClosureEvent extends Equatable {
  const ClosureEvent();

  @override
  List<Object?> get props => [];
}

/// Charge la caisse en cours.
class ClosureLoadRequested extends ClosureEvent {
  const ClosureLoadRequested();
}

/// Comptage validé : l'attendu et l'écart sont désormais affichés.
class ClosureCounted extends ClosureEvent {
  const ClosureCounted(this.counted);

  final int counted;

  @override
  List<Object?> get props => [counted];
}

/// Valide la clôture avec le montant compté.
class ClosureSubmitted extends ClosureEvent {
  const ClosureSubmitted({required this.counted, this.reason, this.comment});

  final int counted;
  final ClosureReason? reason;
  final String? comment;

  @override
  List<Object?> get props => [counted, reason, comment];
}

/// Imprime le ticket Z d'une clôture.
class TicketZPrintRequested extends ClosureEvent {
  const TicketZPrintRequested(this.closure);

  final CashierClosure closure;

  @override
  List<Object?> get props => [closure];
}
