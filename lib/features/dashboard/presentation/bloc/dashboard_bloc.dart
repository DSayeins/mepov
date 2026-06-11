import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/models/dashboard_data.dart';
import 'package:mepov/features/dashboard/domain/usecases/get_dashboard.dart';

part 'dashboard_event.dart';
part 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc({required GetDashboard getDashboard})
      : _getDashboard = getDashboard,
        super(DashboardInitial()) {
    on<LoadDashboardRequested>(_onLoad);
  }

  final GetDashboard _getDashboard;

  Future<void> _onLoad(
    LoadDashboardRequested event,
    Emitter<DashboardState> emit,
  ) async {
    emit(DashboardLoading());
    final result = await _getDashboard();
    result.fold(
      (failure) => emit(DashboardFailure(failure.message)),
      (tuple) {
        final (data, cachedAt) = tuple;
        emit(DashboardLoaded(data, isOffline: cachedAt != null, cachedAt: cachedAt));
      },
    );
  }
}
