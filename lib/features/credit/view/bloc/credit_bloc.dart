import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/credit_data.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/features/credit/controller/credit_controller.dart';

part 'credit_event.dart';
part 'credit_state.dart';

class CreditBloc extends Bloc<CreditEvent, CreditState> {
  final CreditController _controller;

  CreditBloc(this._controller) : super(CreditInitial()) {
    on<CreditInit>(_onInit);
    on<CreditExportExcel>(_onExportExcel);
    on<CreditGetPayments>(_onGetPayments);
    on<CreditStorePayment>(_onStorePayment);
    on<CreditPaymentExportExcel>(_onPaymentExportExcel);
  }

  Future<void> _onInit(CreditInit event, Emitter emit) async {
    try {
      emit(CreditLoad());
      final credits = await _controller.getCredits();
      emit(CreditProvideData(credits: credits));
    } on CustomException catch (e) {
      emit(CreditFail(message: e.message));
    }
  }

  Future<void> _onExportExcel(CreditExportExcel event, Emitter emit) async {
    try {
      emit(CreditProcess());
      await _controller.exportExcel(event.credits);
      emit(CreditExportSuccess());
    } on CustomException catch (e) {
      emit(CreditFail(message: e.message));
    }
  }

  Future<void> _onPaymentExportExcel(CreditPaymentExportExcel event, Emitter emit) async {
    try {
      emit(CreditProcess());
      await _controller.paymentExportExcel(event.credit, event.payments);
      emit(CreditExportSuccess());
    } on CustomException catch (e) {
      emit(CreditFail(message: e.message));
    }
  }

  Future<void> _onGetPayments(CreditGetPayments event, Emitter emit) async {
    try {
      emit(CreditLoadPayment());
      final payments = await _controller.getPayments(event.creditId);
      final credit = await _controller.getCredit(event.creditId);
      emit(CreditProvidePayments(payments: payments, credit: credit));
    } on CustomException catch (e) {
      emit(CreditFail(message: e.message));
    }
  }

  Future<void> _onStorePayment(CreditStorePayment event, Emitter emit) async {
    try {
      emit(CreditProcess());
      await _controller.storePayment(event.data);
      emit(CreditSuccess());
    } on CustomException catch (e) {
      print(e.message);
      emit(CreditFail(message: e.message));
    }
  }
}
