// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';
import 'package:mepov/cores/constantes/convert.dart';

class PaymentSummary extends Equatable {
  final String method;
  final int amount;

  const PaymentSummary({required this.method, required this.amount});

  PaymentSummary copyWith({String? method, int? amount}) {
    return PaymentSummary(method: method ?? this.method, amount: amount ?? this.amount);
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'method': method, 'amount': amount};
  }

  factory PaymentSummary.fromMap(Map<String, dynamic> map) {
    return PaymentSummary(method: (map['method'] ?? '') as String, amount: Convert.toint(map['amount']));
  }

  @override
  List<Object> get props => [method, amount];
}
