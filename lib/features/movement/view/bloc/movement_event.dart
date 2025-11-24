part of 'movement_bloc.dart';

sealed class MovementEvent extends Equatable {
  const MovementEvent();

  @override
  List<Object?> get props => [];
}

final class MovementInit extends MovementEvent {
  final int productId;

  const MovementInit(this.productId);
}

final class MovementRefresh extends MovementEvent {
  final int productId;

  const MovementRefresh(this.productId);
}

final class MovementStore extends MovementEvent {
  final Map<String, dynamic> data;

  const MovementStore(this.data);
}

final class MovementDelete extends MovementEvent {
  final int id;

  const MovementDelete(this.id);
}

final class MovementRefreshProduct extends MovementEvent {
  final int productId;

  const MovementRefreshProduct(this.productId);
}

final class MovementExportExcel extends MovementEvent {
  final Product product;
  final List<Movement> movements;

  const MovementExportExcel(this.product, this.movements);
}
