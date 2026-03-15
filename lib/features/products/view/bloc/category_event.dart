part of 'category_bloc.dart';

sealed class CategoryEvent extends Equatable {
  const CategoryEvent();
  @override
  List<Object> get props => [];
}

final class CategoryInit extends CategoryEvent {
  const CategoryInit();
}

final class CategoryCreate extends CategoryEvent {
  const CategoryCreate({required this.name, required this.colorIndex});
  final String name;
  final int colorIndex;
  @override
  List<Object> get props => [name, colorIndex];
}

final class CategoryUpdate extends CategoryEvent {
  const CategoryUpdate(this.category);
  final Category category;
  @override
  List<Object> get props => [category];
}

final class CategoryDelete extends CategoryEvent {
  const CategoryDelete(this.id);
  final int id;
  @override
  List<Object> get props => [id];
}
