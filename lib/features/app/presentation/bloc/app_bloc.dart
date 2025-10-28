import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'app_event.dart';
part 'app_state.dart';

class AppBloc extends Bloc<AppEvent, AppState> {
  AppBloc() : super(AppInitial()) {
    on<OnDisplayDashboard>(_onDisplayDashboard);
    on<OnDisplayProduct>(_onDisplayProduct);
    on<OnDisplaySale>(_onDisplaySale);
    on<OnDisplayStock>(_onDisplayStock);
    on<OnDisplayCashRegister>((event, emit) {
      emit(AppDisplayCashRegister());
    });
    on<OnDisplaySpent>((event, emit) {
      emit(AppDisplaySpent());
    });

    on<OnDisplayBringBackScreen>((event, emit) {
      emit(AppDisplayBringBackScreen());
    });
  }

  Future<void> _onDisplayDashboard(
    OnDisplayDashboard event,
    Emitter emit,
  ) async {
    emit(AppDisplayDashboard());
  }

  Future<void> _onDisplayProduct(
    OnDisplayProduct event,
    Emitter emit,
  ) async {
    emit(AppDisplayProduct());
  }

  Future<void> _onDisplaySale(OnDisplaySale event, Emitter emit) async {
    emit(AppDisplaySale());
  }

  Future<void> _onDisplayStock(OnDisplayStock event, Emitter emit) async {
    emit(AppDisplayStock());
  }
}
