import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/stats_data.dart';
import 'package:mepov/features/stats/controller/stats_controller.dart';

part 'stats_event.dart';
part 'stats_state.dart';

// ─────────────────────────────────────────────
//  STATS BLOC
// ─────────────────────────────────────────────

class StatsBloc extends Bloc<StatsEvent, StatsState> {
  final StatsController _controller;
  StatsPeriod _currentPeriod = StatsPeriod.month;

  StatsBloc(this._controller) : super(const StatsInitial()) {
    on<StatsInit>(_onInit);
    on<StatsRefresh>(_onRefresh);
    on<StatsChangePeriod>(_onChangePeriod);
  }

  Future<void> _onInit(StatsInit event, Emitter<StatsState> emit) async {
    await _load(emit);
  }

  Future<void> _onRefresh(StatsRefresh event, Emitter<StatsState> emit) async {
    await _load(emit);
  }

  Future<void> _onChangePeriod(StatsChangePeriod event, Emitter<StatsState> emit) async {
    _currentPeriod = event.period;
    await _load(emit);
  }

  Future<void> _load(Emitter<StatsState> emit) async {
    try {
      emit(const StatsLoading());
      final stats = await _controller.getStats(_currentPeriod);
      emit(StatsLoaded(stats));
    } catch (e) {
      if (e is CustomException) debugPrint(e.message);
      emit(StatsError(e is CustomException ? e.message : 'Une erreur est survenue'));
    }
  }
}
