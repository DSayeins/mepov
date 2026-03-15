part of 'launch_bloc.dart';

// ─────────────────────────────────────────────
//  LAUNCH EVENTS
// ─────────────────────────────────────────────

sealed class LaunchEvent extends Equatable {
  const LaunchEvent();

  @override
  List<Object> get props => [];
}

/// Initialise l'application
final class LaunchInit extends LaunchEvent {
  const LaunchInit();
}
