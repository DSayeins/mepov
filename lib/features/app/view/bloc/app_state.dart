part of 'app_bloc.dart';

sealed class AppState extends Equatable {
  const AppState();

  @override
  List<Object> get props => [];
}

final class AppInitial extends AppState {}

final class AppLoad extends AppState {}

final class AppFail extends AppState {
  final String message;

  const AppFail(this.message);
}

final class AppSuccess extends AppState {}
