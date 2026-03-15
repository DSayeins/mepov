part of 'stats_bloc.dart';

// ─────────────────────────────────────────────
//  STATS EVENTS
// ─────────────────────────────────────────────

sealed class StatsEvent extends Equatable {
  const StatsEvent();

  @override
  List<Object?> get props => [];
}

final class StatsInit extends StatsEvent {
  const StatsInit();
}

final class StatsRefresh extends StatsEvent {
  const StatsRefresh();
}

final class StatsChangePeriod extends StatsEvent {
  const StatsChangePeriod(this.period);

  final StatsPeriod period;

  @override
  List<Object?> get props => [period];
}
