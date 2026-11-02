import 'package:equatable/equatable.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/sale.dart';

class Client extends Equatable {
  const Client({
    required this.id,
    required this.name,
    required this.createdAt,
    this.phone,
    this.sales,
  });

  final String id;
  final String name;
  final String? phone;
  final DateTime createdAt;

  /// Ventes associées — null si non encore chargées.
  final List<Sale>? sales;

  /// Initiale affichée dans l'avatar ; « ? » si le nom est vide.
  String get initial {
    final trimmed = name.trim();
    return trimmed.isEmpty ? AppTexts.unknownInitial : trimmed[0].toUpperCase();
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    if (phone != null) 'phone': phone,
    'created_at': createdAt.toIso8601String(),
  };

  factory Client.fromMap(Map<String, dynamic> map) => Client(
    id:        map['id'] as String,
    name:      map['name'] as String,
    phone:     map['phone'] as String?,
    createdAt: DateTime.parse(map['created_at'] as String),
    sales: map['sales'] != null
        ? (map['sales'] as List<dynamic>).map((e) => Sale.fromMap(e as Map<String, dynamic>)).toList()
        : null,
  );

  Client copyWith({
    String? id,
    String? name,
    String? phone,
    DateTime? createdAt,
    List<Sale>? sales,
  }) => Client(
    id:        id ?? this.id,
    name:      name ?? this.name,
    phone:     phone ?? this.phone,
    createdAt: createdAt ?? this.createdAt,
    sales:     sales ?? this.sales,
  );

  @override
  List<Object?> get props => [id, name, phone, createdAt, sales];
}
