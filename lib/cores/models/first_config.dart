import 'package:equatable/equatable.dart';

class FirstConfig extends Equatable {
  const FirstConfig({required this.configuredAt});

  final DateTime configuredAt;

  factory FirstConfig.fromMap(Map<String, dynamic> map) => FirstConfig(
    configuredAt: DateTime.parse(map['configured_at'] as String),
  );

  Map<String, dynamic> toMap() => {
    'id':            1,
    'configured_at': configuredAt.toIso8601String(),
  };

  @override
  List<Object> get props => [configuredAt];
}
