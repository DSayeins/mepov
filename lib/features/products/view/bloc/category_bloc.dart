import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/category.dart';
import 'package:mepov/features/products/controller/category_controller.dart';

part 'category_event.dart';
part 'category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final CategoryController _controller;

  CategoryBloc(this._controller) : super(const CategoryInitial()) {
    on<CategoryInit>(_onInit);
    on<CategoryCreate>(_onCreate);
    on<CategoryUpdate>(_onUpdate);
    on<CategoryDelete>(_onDelete);
  }

  Future<void> _onInit(CategoryInit event, Emitter<CategoryState> emit) async {
    try {
      emit(const CategoryLoading());
      final cats = await _controller.getAll(forceRefresh: true);
      emit(CategoryLoaded(cats));
    } catch (e) {
      emit(CategoryError(e.toString()));
    }
  }

  Future<void> _onCreate(CategoryCreate event, Emitter<CategoryState> emit) async {
    try {
      emit(const CategoryLoading());
      await _controller.create(event.name, event.colorIndex);
      final cats = await _controller.getAll(forceRefresh: true);
      emit(CategoryLoaded(cats));
    } catch (e) {
      emit(CategoryError(e.toString()));
    }
  }

  Future<void> _onUpdate(CategoryUpdate event, Emitter<CategoryState> emit) async {
    try {
      emit(const CategoryLoading());
      await _controller.update(event.category);
      final cats = await _controller.getAll(forceRefresh: true);
      emit(CategoryLoaded(cats));
    } catch (e) {
      emit(CategoryError(e.toString()));
    }
  }

  Future<void> _onDelete(CategoryDelete event, Emitter<CategoryState> emit) async {
    try {
      emit(const CategoryLoading());
      await _controller.delete(event.id);
      final cats = await _controller.getAll(forceRefresh: true);
      emit(CategoryLoaded(cats));
    } catch (e) {
      emit(CategoryError(e.toString()));
    }
  }
}
