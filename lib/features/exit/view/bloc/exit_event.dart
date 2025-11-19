part of 'exit_bloc.dart';

sealed class ExitEvent extends Equatable {
  const ExitEvent();

  @override
  List<Object> get props => [];
}

final class ExitInit extends ExitEvent {
  final int productId;

  const ExitInit(this.productId);
}

final class ExitDelete extends ExitEvent {
  final int id;

  const ExitDelete(this.id);
}

final class ExitStore extends ExitEvent {
  final Map<String, dynamic> data;

  const ExitStore(this.data);
}

final class ExitRefreshProduct extends ExitEvent {
  final int productId;

  const ExitRefreshProduct(this.productId);
}
