// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/constantes/convert.dart';

class ExpenseSummary extends Equatable {
  final String description;
  final int amount;

  const ExpenseSummary({required this.description, required this.amount});

  ExpenseSummary copyWith({String? description, int? amount}) {
    return ExpenseSummary(description: description ?? this.description, amount: amount ?? this.amount);
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'description': description, 'amount': amount};
  }

  factory ExpenseSummary.fromMap(Map<String, dynamic> map) {
    return ExpenseSummary(description: (map['description'] ?? '') as String, amount: Convert.toint(map['amount'] ?? 0));
  }

  @override
  List<Object> get props => [description, amount];
}
