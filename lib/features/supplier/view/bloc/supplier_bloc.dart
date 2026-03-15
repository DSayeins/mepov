import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/supplier.dart';
import 'package:mepov/features/supplier/controller/supplier_controller.dart';

part 'supplier_event.dart';
part 'supplier_state.dart';

class SupplierBloc extends Bloc<SupplierEvent, SupplierState> {
  SupplierBloc(this._controller) : super(SupplierInitial()) {
    on<SupplierInit>(_onInit);
    on<SupplierSearch>(_onSearch);
    on<SupplierCreate>(_onCreate);
    on<SupplierUpdate>(_onUpdate);
    on<SupplierDelete>(_onDelete);
  }

  final SupplierController _controller;
  List<Supplier> _all = [];

  Future<void> _onInit(SupplierInit event, Emitter emit) async {
    emit(SupplierLoading());
    try {
      _all = await _controller.getAll();
      emit(SupplierLoaded(_all));
    } catch (e) {
      emit(SupplierError(e.toString()));
    }
  }

  Future<void> _onSearch(SupplierSearch event, Emitter emit) async {
    final query = event.query.trim().toLowerCase();
    if (query.isEmpty) {
      emit(SupplierLoaded(_all));
      return;
    }
    final filtered = _all.where((s) => s.name.toLowerCase().contains(query)).toList();
    emit(SupplierLoaded(filtered));
  }

  Future<void> _onCreate(SupplierCreate event, Emitter emit) async {
    emit(SupplierProcessing());
    try {
      await _controller.create(event.supplier);
      _all = await _controller.getAll();
      emit(SupplierCreated());
      emit(SupplierLoaded(_all));
    } catch (e) {
      emit(SupplierError(e.toString()));
    }
  }

  Future<void> _onUpdate(SupplierUpdate event, Emitter emit) async {
    emit(SupplierProcessing());
    try {
      await _controller.update(event.supplier);
      _all = await _controller.getAll();
      emit(SupplierUpdated());
      emit(SupplierLoaded(_all));
    } catch (e) {
      emit(SupplierError(e.toString()));
    }
  }

  Future<void> _onDelete(SupplierDelete event, Emitter emit) async {
    emit(SupplierProcessing());
    try {
      await _controller.delete(event.id);
      _all = await _controller.getAll();
      emit(SupplierDeleted());
      emit(SupplierLoaded(_all));
    } catch (e) {
      emit(SupplierError(e.toString()));
    }
  }
}
