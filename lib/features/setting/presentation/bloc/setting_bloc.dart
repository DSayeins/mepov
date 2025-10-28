import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'setting_event.dart';
part 'setting_state.dart';

class SettingBloc extends Bloc<SettingEvent, SettingState> {
  int firstValue = 0;
  int secondValue = 100;

  SettingBloc() : super(SettingInitial()) {
    on<SettingEvent>((event, emit) {});
    on<SettingIncrementValue>(_onSettingIncrementValue);
    on<SettingDecrementValue>(_onSettingDecrementValue);
  }

  Future<void> _onSettingIncrementValue(SettingIncrementValue event, Emitter emit) async {
    firstValue++;
    emit(SettingValueIncremented(firstValue));
  }

  Future<void> _onSettingDecrementValue(
    SettingDecrementValue event,
    Emitter emit,
  ) async {
    if (secondValue > 0) {
      secondValue--;
    }
    emit(SettingValueDecremented(secondValue));
  }
}
