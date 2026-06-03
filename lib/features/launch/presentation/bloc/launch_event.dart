part of 'launch_bloc.dart';

sealed class LaunchEvent extends Equatable {
  const LaunchEvent();

  @override
  List<Object> get props => [];
}

final class LaunchInitEvent extends LaunchEvent {
  const LaunchInitEvent();
}
