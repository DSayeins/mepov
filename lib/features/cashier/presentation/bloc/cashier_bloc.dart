import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/features/cashier/domain/models/cashier_history.dart';
import 'package:mepov/features/cashier/domain/usecases/export_cashier.dart';
import 'package:mepov/features/cashier/domain/usecases/get_cashier.dart';
import 'package:mepov/features/cashier/domain/usecases/print_ticket_z.dart';

part 'cashier_event.dart';
part 'cashier_state.dart';

class CashierBloc extends Bloc<CashierEvent, CashierState> {
  CashierBloc({
    required GetCashier getCashier,
    required ExportCashier exportCashier,
    required PrintTicketZ printTicketZ,
  })  : _getCashier = getCashier,
        _exportCashier = exportCashier,
        _printTicketZ = printTicketZ,
        super(CashierInitial()) {
    on<LoadCashierRequested>(_onLoad);
    on<ExportCashierRequested>(_onExport);
    on<TicketZReprintRequested>(_onReprint);
  }

  final GetCashier _getCashier;
  final ExportCashier _exportCashier;
  final PrintTicketZ _printTicketZ;

  /// Dernier historique chargé, rétabli après un échec d'impression.
  CashierHistory _history = const CashierHistory();

  Future<void> _onLoad(LoadCashierRequested event, Emitter<CashierState> emit) async {
    emit(CashierLoading());
    final result = await _getCashier(from: event.from, to: event.to);
    result.fold(
      (failure) => emit(CashierFailure(failure.message)),
      (history) {
        _history = history;
        emit(CashierLoaded(history));
      },
    );
  }

  Future<void> _onExport(ExportCashierRequested event, Emitter<CashierState> emit) async {
    emit(CashierExporting(event.entries));
    final result = await _exportCashier(event.entries);
    result.fold(
      (failure) => emit(CashierExportFailure(event.entries, failure.message)),
      (_) => emit(CashierExported(event.entries)),
    );
  }

  /// Réimpression à l'identique depuis l'instantané ; en cas d'échec, message puis retour à la liste
  /// (un second échec identique est ainsi lui aussi signalé).
  Future<void> _onReprint(TicketZReprintRequested event, Emitter<CashierState> emit) async {
    final result = await _printTicketZ(event.closure);
    result.fold(
      (failure) {
        emit(CashierPrintFailure(_history.entries, failure.message));
        emit(CashierLoaded(_history));
      },
      (_) {},
    );
  }
}
