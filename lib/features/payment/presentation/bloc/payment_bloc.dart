import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/features/credit/presentation/bloc/credit_count_cubit.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mepov/features/payment/domain/usecases/create_payment.dart';

part 'payment_event.dart';
part 'payment_state.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  PaymentBloc({
    required CreatePayment createPayment,
    required CreditCountCubit creditCountCubit,
    required ActivityLogService activityLogService,
  }) : _createPayment = createPayment,
       _creditCountCubit = creditCountCubit,
       _activityLogService = activityLogService,
       super(PaymentInitial()) {
    on<CreatePaymentRequested>(_onCreate);
    on<CreatePaymentsRequested>(_onCreateMany);
  }

  final CreatePayment _createPayment;
  final CreditCountCubit _creditCountCubit;
  final ActivityLogService _activityLogService;

  Future<void> _onCreate(CreatePaymentRequested event, Emitter<PaymentState> emit) async {
    emit(PaymentLoading());
    final result = await _createPayment(event.payment);
    result.fold(
      (failure) => emit(PaymentFailure(failure.message)),
      (_) {
        _activityLogService.log(ActivityAction.paymentCreated);
        _creditCountCubit.load();
        emit(PaymentCreated());
      },
    );
  }

  Future<void> _onCreateMany(CreatePaymentsRequested event, Emitter<PaymentState> emit) async {
    emit(PaymentLoading());
    for (final payment in event.payments) {
      final result = await _createPayment(payment);
      final failure = result.fold((f) => f, (_) => null);
      if (failure != null) {
        emit(PaymentFailure(failure.message));
        return;
      }
    }
    _activityLogService.log(ActivityAction.paymentCreated);
    _creditCountCubit.load();
    emit(PaymentCreated());
  }
}
