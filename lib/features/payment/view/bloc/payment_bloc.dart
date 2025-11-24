import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/transaction_history.dart';
import 'package:mepov/features/payment/controller/payment_controller.dart';

part 'payment_event.dart';
part 'payment_state.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  final PaymentController _controller;

  PaymentBloc(this._controller) : super(PaymentInitial()) {
    on<PaymentInit>(_onInit);
    on<PaymentCalculate>(_onCalculate);
    on<PaymentStore>(_onStore);
  }

  Future<void> _onInit(PaymentInit event, Emitter emit) async {
    try {
      emit(PaymentLoad());
      final payments = await _controller.getAll(event.transactionId);
      final transaction = await _controller.getTransaction(event.transactionId);
      emit(PaymentProvideData(payments, transaction));
    } on CustomException catch (e) {
      emit(PaymentFail(e.message));
    }
  }

  Future<void> _onCalculate(PaymentCalculate event, Emitter emit) async {
    try {
      emit(PaymentProcess());

      final payments = event.payments;
      int paid = 0;
      int remain = 0;

      for (var payment in payments) {
        paid += payment.amount;
      }

      remain = event.net - paid;

      emit(PaymentExposeCalcul(paid, remain));
    } on CustomException catch (e) {
      emit(PaymentFail(e.message));
    }
  }

  Future<void> _onStore(PaymentStore event, Emitter emit) async {
    try {
      emit(PaymentProcess());
      final remain = event.data['remain'] as int;
      final payment = Payment.fromMap(event.data);
      await _controller.store(payment);

      if (remain == 0) {
        await _controller.updateTransaction(payment.saleId);
      }
      emit(PaymentSuccess());
    } on CustomException catch (e) {
      emit(PaymentFail(e.message));
    }
  }
}
