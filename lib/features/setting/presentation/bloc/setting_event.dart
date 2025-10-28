part of 'setting_bloc.dart';

@immutable
sealed class SettingEvent {}

final class SettingIncrementValue extends SettingEvent {}

final class SettingDecrementValue extends SettingEvent {}
