import 'package:equatable/equatable.dart';

class Expense extends Equatable {
  const Expense({
    required this.id,
    required this.amount,
    required this.category,
    required this.createdAt,
    this.description,
  });

  final String id;
  final int amount;
  final String? description;
  final String category;
  final DateTime createdAt;

  factory Expense.fromMap(Map<String, dynamic> map) => Expense(
    id: map['id'] as String,
    amount: map['amount'] as int,
    description: map['description'] as String?,
    category: map['category'] as String,
    createdAt: DateTime.parse(map['created_at'] as String),
  );

  Map<String, dynamic> toMap() => {
    'amount': amount,
    if (description != null) 'description': description,
    'category': category,
    'created_at': createdAt.toIso8601String(),
  };

  Expense copyWith({
    String? id,
    int? amount,
    String? description,
    String? category,
    DateTime? createdAt,
  }) => Expense(
    id: id ?? this.id,
    amount: amount ?? this.amount,
    description: description ?? this.description,
    category: category ?? this.category,
    createdAt: createdAt ?? this.createdAt,
  );

  @override
  List<Object?> get props => [id, amount, description, category, createdAt];
}
