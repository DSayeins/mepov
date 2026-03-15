part of 'stats_bloc.dart';

// ─────────────────────────────────────────────
//  STATS STATES
// ─────────────────────────────────────────────

sealed class StatsState extends Equatable {
  const StatsState();

  @override
  List<Object?> get props => [];
}

final class StatsInitial extends StatsState {
  const StatsInitial();
}

final class StatsLoading extends StatsState {
  const StatsLoading();
}

final class StatsLoaded extends StatsState {
  const StatsLoaded(this.stats);

  final StatsData stats;

  @override
  List<Object?> get props => [stats];
}

final class StatsError extends StatsState {
  const StatsError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
