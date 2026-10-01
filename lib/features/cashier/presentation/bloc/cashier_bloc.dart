import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/features/cashier/domain/usecases/export_cashier.dart';
import 'package:mepov/features/cashier/domain/usecases/get_cashier.dart';

part 'cashier_event.dart';
part 'cashier_state.dart';

class CashierBloc extends Bloc<CashierEvent, CashierState> {
  CashierBloc({
    required GetCashier getCashier,
    required ExportCashier exportCashier,
  })  : _getCashier = getCashier,
        _exportCashier = exportCashier,
        super(CashierInitial()) {
    on<LoadCashierRequested>(_onLoad);
    on<ExportCashierRequested>(_onExport);
  }

  final GetCashier _getCashier;
  final ExportCashier _exportCashier;

  Future<void> _onLoad(LoadCashierRequested event, Emitter<CashierState> emit) async {
    emit(CashierLoading());
    final result = await _getCashier(from: event.from, to: event.to);
    result.fold(
      (failure) => emit(CashierFailure(failure.message)),
      (entries) => emit(CashierLoaded(entries)),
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
}
