import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/entry.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/features/entry/controller/entry_controller.dart';

part 'entry_event.dart';
part 'entry_state.dart';

class EntryBloc extends Bloc<EntryEvent, EntryState> {
  final EntryController _controller;

  List<Entry> entries = [];

  EntryBloc(this._controller) : super(EntryInitial()) {
    on<EntryInit>(_onInit);
    on<EntryDelete>(_onDelete);
    on<EntryStore>(_onStore);
  }

  Future<void> _onDelete(EntryDelete event, Emitter emit) async {
    try {
      emit(EntryProcess());
      await _controller.delete(event.id);
      emit(EntrySuccess());
    } on CustomException catch (e) {
      emit(EntryFail(e.message));
    }
  }

  Future<void> _onInit(EntryInit event, Emitter emit) async {
    try {
      emit(EntryLoad());
      entries = await _controller.getAllByProduct(event.productId);
      emit(EntryProvideData(entries));
    } on CustomException catch (e) {
      emit(EntryFail(e.message));
    }
  }

  Future<void> _onStore(EntryStore event, Emitter emit) async {
    try {
      emit(EntryProcess());
      await _controller.store(Entry.fromMap(event.data));
      emit(EntrySuccess());
    } on CustomException catch (e) {
      emit(EntryFail(e.message));
    }
  }

  Future<void> _onRefreshProduct(
    EntryRefreshProduct event,
    Emitter emit,
  ) async {
    try {
      emit(EntryRefresh());
      final product = await _controller.getProduct(event.productId);
      emit(EntryProvideProduct(product));
    } on CustomException catch (e) {
      emit(EntryFail(e.message));
    }
  }
}
