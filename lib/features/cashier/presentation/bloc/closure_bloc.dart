import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:mepov/features/cashier/domain/models/current_register.dart';
import 'package:mepov/features/cashier/domain/usecases/close_cash_register.dart';
import 'package:mepov/features/cashier/domain/usecases/get_current_register.dart';
import 'package:mepov/features/cashier/domain/usecases/print_ticket_z.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';

part 'closure_event.dart';
part 'closure_state.dart';

class ClosureBloc extends Bloc<ClosureEvent, ClosureState> {
  ClosureBloc({
    required GetCurrentRegister getCurrentRegister,
    required CloseCashRegister closeCashRegister,
    required PrintTicketZ printTicketZ,
    required ActivityLogService activityLogService,
  }) : _getCurrentRegister = getCurrentRegister,
       _closeCashRegister = closeCashRegister,
       _printTicketZ = printTicketZ,
       _activityLogService = activityLogService,
       super(const ClosureInitial()) {
    on<ClosureLoadRequested>(_onLoad);
    on<ClosureCounted>(_onCounted);
    on<ClosureSubmitted>(_onSubmit);
    on<TicketZPrintRequested>(_onPrint);
  }

  final GetCurrentRegister _getCurrentRegister;
  final CloseCashRegister _closeCashRegister;
  final PrintTicketZ _printTicketZ;
  final ActivityLogService _activityLogService;

  Future<void> _onLoad(ClosureLoadRequested event, Emitter<ClosureState> emit) async {
    emit(const ClosureLoading());
    final result = await _getCurrentRegister();
    result.fold((failure) => emit(ClosureFailure(failure.message)), (register) => emit(ClosureReady(register)));
  }

  /// Journalise un comptage avec écart dès son affichage : s'il est refait ensuite (« Recompter », ou écran
  /// quitté puis rouvert), le premier montant reste consultable.
  Future<void> _onCounted(ClosureCounted event, Emitter<ClosureState> emit) async {
    final current = state;
    if (current is! ClosureReady) return;
    final gap = event.counted - current.register.entry.cashBalance;
    if (gap == 0) return;
    await _activityLogService.log(
      ActivityAction.cashierCounted,
      details: AppTexts.closureLogCount(Convert.numberToDisplay(event.counted), Convert.signedNumberToDisplay(gap)),
    );
  }

  Future<void> _onSubmit(ClosureSubmitted event, Emitter<ClosureState> emit) async {
    // Garde synchrone (avant tout await) : ignore un second envoi ou une caisse vide.
    final current = state;
    if (current is! ClosureReady || current.register.isEmpty) return;
    emit(ClosureSubmitting(current.register));
    final result = await _closeCashRegister(counted: event.counted, reason: event.reason, comment: event.comment);
    await result.fold((failure) async => emit(ClosureFailure(failure.message)), (closure) async {
      await _activityLogService.log(
        ActivityAction.cashierClosed,
        details: closure.gap == 0
            ? AppTexts.closureLogJust(closure.number)
            : AppTexts.closureLogGap(closure.number, Convert.signedNumberToDisplay(closure.gap)),
      );
      emit(ClosureDone(closure));
    });
  }

  Future<void> _onPrint(TicketZPrintRequested event, Emitter<ClosureState> emit) async {
    final result = await _printTicketZ(event.closure);
    result.fold((failure) => emit(ClosureFailure(failure.message)), (_) {});
  }
}
