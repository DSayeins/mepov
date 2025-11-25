part of 'launch_bloc.dart';

sealed class LaunchState extends Equatable {
  const LaunchState();

  @override
  List<Object> get props => [];
}

final class LaunchInitial extends LaunchState {}

final class LaunchLoading extends LaunchState {}

final class LaunchSuccess extends LaunchState {}

final class LaunchFailure extends LaunchState {
  final String message;

  const LaunchFailure(this.message);
}
