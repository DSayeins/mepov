import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/features/cashier/domain/usecases/get_cashier.dart';

part 'cashier_event.dart';
part 'cashier_state.dart';

class CashierBloc extends Bloc<CashierEvent, CashierState> {
  CashierBloc({required GetCashier getCashier}) : _getCashier = getCashier, super(CashierInitial()) {
    on<LoadCashierRequested>(_onLoad);
  }

  final GetCashier _getCashier;

  Future<void> _onLoad(LoadCashierRequested event, Emitter<CashierState> emit) async {
    emit(CashierLoading());
    final result = await _getCashier();
    result.fold(
      (failure) => emit(CashierFailure(failure.message)),
      (entries) => emit(CashierLoaded(entries)),
    );
  }
}
