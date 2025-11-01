import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/entry.dart';
import 'package:mepov/features/stock_history/entry/controller/entry_controller.dart';

part 'entry_event.dart';
part 'entry_state.dart';

class EntryBloc extends Bloc<EntryEvent, EntryState> {
  final EntryController _controller;

  List<Entry> entries = [];

  EntryBloc(this._controller) : super(EntryInitial()) {
    on<EntryInit>(_onInit);
    on<EntryDelete>(_onDelete);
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
      entries = await _controller.getAllByStock(event.stockId);
      emit(EntryProvideData(entries));
    } on CustomException catch (e) {
      emit(EntryFail(e.message));
    }
  }
}
