import 'package:equatable/equatable.dart';

class Expense extends Equatable {
  const Expense({
    required this.id,
    required this.shopId,
    required this.amount,
    required this.description,
    required this.category,
    required this.date,
  });

  final int id;
  final int shopId;
  final int amount;
  final String description;
  final String category;
  final DateTime date;

  factory Expense.fromMap(Map<String, dynamic> map) => Expense(
    id:          map['id']          as int,
    shopId:      map['shop_id']     as int,
    amount:      map['amount']      as int,
    description: map['description'] as String,
    category:    map['category']    as String,
    date:        DateTime.parse(map['date'] as String),
  );

  Map<String, dynamic> toMap() => {
    'shop_id':     shopId,
    'amount':      amount,
    'description': description,
    'category':    category,
    'date':        date.toIso8601String(),
  };

  @override
  List<Object> get props => [id, shopId, amount, description, category, date];
}
