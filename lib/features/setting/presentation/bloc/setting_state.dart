part of 'setting_bloc.dart';

@immutable
sealed class SettingState {}

final class SettingInitial extends SettingState {}

final class SettingValueIncremented extends SettingState {
  final int value;

  SettingValueIncremented(this.value);
}

final class SettingValueDecremented extends SettingState {
  final int value;

  SettingValueDecremented(this.value);
}
