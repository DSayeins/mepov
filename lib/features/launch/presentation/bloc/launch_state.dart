part of 'launch_bloc.dart';

sealed class LaunchState extends Equatable {
  const LaunchState();

  @override
  List<Object> get props => [];
}

final class LaunchInitial extends LaunchState {}

final class LaunchLoading extends LaunchState {}

final class LaunchFirstConfig extends LaunchState {}

final class LaunchAuthenticated extends LaunchState {}

final class LaunchAuthenticatedWithShop extends LaunchState {}

final class LaunchUnauthenticated extends LaunchState {}

final class LaunchFailure extends LaunchState {
  const LaunchFailure(this.message);

  final String message;

  @override
  List<Object> get props => [message];
}
