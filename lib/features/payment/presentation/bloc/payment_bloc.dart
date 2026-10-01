import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/client.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/features/credit/presentation/bloc/credit_count_cubit.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mepov/features/payment/domain/usecases/pay_credit.dart';

part 'payment_event.dart';
part 'payment_state.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  PaymentBloc({
    required PayCredit payCredit,
    required CreditCountCubit creditCountCubit,
    required ActivityLogService activityLogService,
  }) : _payCredit = payCredit,
       _creditCountCubit = creditCountCubit,
       _activityLogService = activityLogService,
       super(PaymentInitial()) {
    on<PayCreditRequested>(_onPayCredit);
  }

  final PayCredit _payCredit;
  final CreditCountCubit _creditCountCubit;
  final ActivityLogService _activityLogService;

  Future<void> _onPayCredit(PayCreditRequested event, Emitter<PaymentState> emit) async {
    emit(PaymentLoading());
    final result = await _payCredit(clientId: event.client.id, amount: event.amount, method: event.method);
    result.fold(
      (failure) => emit(PaymentFailure(failure.message)),
      (_) {
        _activityLogService.log(
          ActivityAction.paymentCreated,
          details: '${event.client.name} · ${Convert.numberToDisplay(event.amount)} · ${event.method.label}',
        );
        _creditCountCubit.load();
        emit(PaymentCreated());
      },
    );
  }
}
