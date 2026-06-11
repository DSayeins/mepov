import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/features/payment/domain/usecases/create_payment.dart';

part 'payment_event.dart';
part 'payment_state.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  PaymentBloc({required CreatePayment createPayment}) : _createPayment = createPayment, super(PaymentInitial()) {
    on<CreatePaymentRequested>(_onCreate);
    on<CreatePaymentsRequested>(_onCreateMany);
  }

  final CreatePayment _createPayment;

  Future<void> _onCreate(CreatePaymentRequested event, Emitter<PaymentState> emit) async {
    emit(PaymentLoading());
    final result = await _createPayment(event.payment);
    result.fold((failure) => emit(PaymentFailure(failure.message)), (_) => emit(PaymentCreated()));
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
    emit(PaymentCreated());
  }
}
