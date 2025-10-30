import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/refund.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/refund/controller/refund_controller.dart';

part 'refund_event.dart';
part 'refund_state.dart';

class RefundBloc extends Bloc<RefundEvent, RefundState> {
  List<Refund> refunds = [];

  final RefundController _controller;

  RefundBloc(this._controller) : super(RefundInitial()) {
    on<RefundGetList>((event, emit) async {
      try {
        emit(RefundLoad());
        refunds = await _controller.getAll();
        emit(RefundProvideList(refunds));
      } on CustomException catch (e) {
        emit(RefundFail(e.message));
      }
    });
    on<RefundSearchEvent>((event, emit) {
      List<Refund> search = [];

      if (!event.isDescription) {
        // search = refunds
        //     .where((refund) =>
        //         refund.productName.toLowerCase().contains(event.value))
        //     .toList();
      } else {
        search = refunds
            .where((refund) =>
                refund.description.toLowerCase().contains(event.value))
            .toList();
      }

      emit(RefundSearchState(search));
    });

    on<RefundStore>((event, emit) async {
      try {
        emit(RefundLoad());
        await _controller.store(Refund.fromMap(event.data));
        refunds = await _controller.getAll();
        emit(RefundProvideList(refunds));
      } on CustomException catch (e) {
        emit(RefundFail(e.message));
      }
    });
  }
}
