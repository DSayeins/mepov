import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:mepov/features/launch/domain/models/launch_result.dart';
import 'package:mepov/features/launch/domain/usecases/initialize_launch.dart';

part 'launch_event.dart';
part 'launch_state.dart';

class LaunchBloc extends Bloc<LaunchEvent, LaunchState> {
  LaunchBloc({required InitializeLaunch initializeLaunch})
    : _initializeLaunch = initializeLaunch,
      super(LaunchInitial()) {
    on<LaunchInitEvent>(_onInit);
  }

  final InitializeLaunch _initializeLaunch;

  Future<void> _onInit(LaunchInitEvent event, Emitter<LaunchState> emit) async {
    emit(LaunchLoading());
    final result = await _initializeLaunch();
    result.fold(
      (failure) => emit(LaunchFailure(failure.message)),
      (launchResult) => switch (launchResult) {
        LaunchFirstConfigResult()           => emit(LaunchFirstConfig()),
        LaunchAuthenticatedResult()         => emit(LaunchAuthenticated()),
        LaunchAuthenticatedWithShopResult() => emit(LaunchAuthenticatedWithShop()),
        LaunchUnauthenticatedResult()       => emit(LaunchUnauthenticated()),
      },
    );
  }
}
