import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/bring_back.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/bring_back/domain/usecases/bring_back_delete.dart';
import 'package:mepov/features/bring_back/domain/usecases/bring_back_get_all.dart';
import 'package:mepov/features/bring_back/domain/usecases/bring_back_get_by_id.dart';
import 'package:mepov/features/bring_back/domain/usecases/bring_back_store.dart';
import 'package:mepov/features/bring_back/domain/usecases/bring_back_update.dart';

part 'bring_back_event.dart';
part 'bring_back_state.dart';

class BringBackBloc extends Bloc<BringBackEvent, BringBackState> {
  List<BringBack> bringBacks = [];

  final BringBackGetAll _getAll;
  final BringBackStore _store;
  final BringBackUpdate _update;
  final BringBackDelete _delete;
  final BringBackGetById _backGetById;

  BringBackBloc({
    getAll,
    store,
    update,
    delete,
    backGetById,
  })  : _getAll = getAll,
        _store = store,
        _update = update,
        _backGetById = backGetById,
        _delete = delete,
        super(BringBackInitial()) {
    on<BringBackDisplayListEvent>((event, emit) async {
      try {
        emit(BringBackLoad());
        bringBacks = await _getAll();
        emit(BringBackFetchList(bringBacks));
      } on CustomException catch (e) {
        emit(BringBackCatchException(e.message));
      }
    });
    on<BringBackSearchEvent>((event, emit) {
      List<BringBack> search = [];

      if (!event.isDescription) {
        search = bringBacks
            .where((bringBack) =>
                bringBack.productName.toLowerCase().contains(event.value))
            .toList();
      } else {
        search = bringBacks
            .where((bringBack) =>
                bringBack.description.toLowerCase().contains(event.value))
            .toList();
      }

      emit(BringBackSearchState(search));
    });

    on<BringBackAddItemEvent>((event, emit) async {
      try {
        emit(BringBackLoad());
        await _store(event.bringBack);
        bringBacks = await _getAll();
        emit(BringBackFetchList(bringBacks));
      } on CustomException catch (e) {
        emit(BringBackCatchException(e.message));
      }
    });
  }
}
