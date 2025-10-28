import 'package:bloc/bloc.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/features/cash_register/domain/usecases/cash_register_get_all.dart';
import 'package:mepov/features/cash_register/domain/usecases/cash_register_get_last.dart';
import 'package:meta/meta.dart';

part 'cash_register_history__event.dart';
part 'cash_register_history__state.dart';

class CashRegisterHistoryBloc extends Bloc<CashRegisterHistoryEvent, CashRegisterHistoryState> {
  final CashRegisterGetAll _getAll;
  final CashRegisterGetLast _last;

  CashRegisterHistoryBloc({getAll, last})
      : _getAll = getAll,
        _last = last,
        super(CashRegisterHistoryInitial()) {
    on<CashRegisterHistoryTotalEvent>((event, emit) async {
      try {
        final registers = await _getAll();

        int earn = 0;
        int spent = 0;

        for (var register in registers) {
          earn += register.amount;
          spent += register.spent;
        }

        emit(CashRegisterHistoryTotal(earn, spent));
      } on CustomException {}
    });
  }
}
