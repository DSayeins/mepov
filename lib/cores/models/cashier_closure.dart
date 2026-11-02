import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/payment_method.dart';

/// Motif d'un écart de caisse.
enum ClosureReason {
  changeError,
  unrecordedSale,
  unrecordedExpense,
  lossOrTheft,
  other;

  String get label => switch (this) {
    ClosureReason.changeError => AppTexts.closureReasonChangeError,
    ClosureReason.unrecordedSale => AppTexts.closureReasonUnrecordedSale,
    ClosureReason.unrecordedExpense => AppTexts.closureReasonUnrecordedExpense,
    ClosureReason.lossOrTheft => AppTexts.closureReasonLossOrTheft,
    ClosureReason.other => AppTexts.closureReasonOther,
  };

  String toDb() => switch (this) {
    ClosureReason.changeError => 'change_error',
    ClosureReason.unrecordedSale => 'unrecorded_sale',
    ClosureReason.unrecordedExpense => 'unrecorded_expense',
    ClosureReason.lossOrTheft => 'loss_or_theft',
    ClosureReason.other => 'other',
  };

  static ClosureReason fromDb(String value) => switch (value) {
    'change_error' => ClosureReason.changeError,
    'unrecorded_sale' => ClosureReason.unrecordedSale,
    'unrecorded_expense' => ClosureReason.unrecordedExpense,
    'loss_or_theft' => ClosureReason.lossOrTheft,
    'other' => ClosureReason.other,
    _ => throw ArgumentError('ClosureReason inconnu : $value'),
  };
}

/// Clôture de caisse validée : instantané figé des totaux de la période.
class CashierClosure extends Equatable {
  const CashierClosure({
    required this.id,
    required this.number,
    required this.shopId,
    required this.shopName,
    required this.periodStart,
    required this.periodEnd,
    required this.paymentsByMethod,
    required this.expense,
    required this.refund,
    required this.cashExpense,
    required this.cashRefund,
    required this.salesCount,
    required this.expensesCount,
    required this.expected,
    required this.counted,
    required this.gap,
    required this.userId,
    required this.userName,
    required this.createdAt,
    this.reason,
    this.comment,
  });

  factory CashierClosure.fromMap(Map<String, Object?> map) {
    final payments = (jsonDecode(map['payments_by_method']! as String) as Map<String, dynamic>).map(
      (method, amount) => MapEntry(PaymentMethod.fromDb(method), amount as int),
    );
    final reason = map['reason'] as String?;
    return CashierClosure(
      id: map['id']! as String,
      number: map['number']! as int,
      shopId: map['shop_id']! as String,
      shopName: map['shop_name']! as String,
      periodStart: DateTime.parse(map['period_start']! as String),
      periodEnd: DateTime.parse(map['period_end']! as String),
      paymentsByMethod: payments,
      expense: map['expense']! as int,
      refund: map['refund']! as int,
      cashExpense: map['cash_expense']! as int,
      cashRefund: map['cash_refund']! as int,
      salesCount: map['sales_count']! as int,
      expensesCount: map['expenses_count']! as int,
      expected: map['expected']! as int,
      counted: map['counted']! as int,
      gap: map['gap']! as int,
      reason: reason == null ? null : ClosureReason.fromDb(reason),
      comment: map['comment'] as String?,
      userId: map['user_id']! as String,
      userName: map['user_name']! as String,
      createdAt: DateTime.parse(map['created_at']! as String),
    );
  }

  final String id;
  final int number;
  final String shopId;
  final String shopName;
  final DateTime periodStart;
  final DateTime periodEnd;
  final Map<PaymentMethod, int> paymentsByMethod;
  final int expense;
  final int refund;
  final int cashExpense;
  final int cashRefund;
  final int salesCount;
  final int expensesCount;

  /// Espèces attendues dans le tiroir.
  final int expected;

  /// Espèces comptées par l'utilisateur.
  final int counted;

  /// Écart : comptées moins attendues.
  final int gap;
  final ClosureReason? reason;
  final String? comment;
  final String userId;
  final String userName;
  final DateTime createdAt;

  /// Montant encaissé, tous modes de paiement confondus.
  int get payment => paymentsByMethod.values.fold(0, (sum, v) => sum + v);

  /// Solde net de la période.
  int get net => payment - expense - refund;

  Map<String, Object?> toMap() => {
    'id': id,
    'number': number,
    'shop_id': shopId,
    'shop_name': shopName,
    'period_start': periodStart.toIso8601String(),
    'period_end': periodEnd.toIso8601String(),
    'payments_by_method': jsonEncode(paymentsByMethod.map((method, amount) => MapEntry(method.toDb(), amount))),
    'expense': expense,
    'refund': refund,
    'cash_expense': cashExpense,
    'cash_refund': cashRefund,
    'sales_count': salesCount,
    'expenses_count': expensesCount,
    'expected': expected,
    'counted': counted,
    'gap': gap,
    'reason': reason?.toDb(),
    'comment': comment,
    'user_id': userId,
    'user_name': userName,
    'created_at': createdAt.toIso8601String(),
  };

  @override
  List<Object?> get props => [
    id,
    number,
    shopId,
    shopName,
    periodStart,
    periodEnd,
    paymentsByMethod,
    expense,
    refund,
    cashExpense,
    cashRefund,
    salesCount,
    expensesCount,
    expected,
    counted,
    gap,
    reason,
    comment,
    userId,
    userName,
    createdAt,
  ];
}
