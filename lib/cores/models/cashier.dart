// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

class Cashier extends Equatable {
  final int id;
  final String number;
  final int payment;
  final int expense;
  final int refund;
  final int total;
  final DateTime date;
  final int openingBalance;
  final int closingBalance; // -1 = ouverte, ≥ 0 = clôturée
  final bool openingBalanceSet; // true = fond d'ouverture explicitement saisi

  const Cashier({
    required this.id,
    required this.number,
    required this.payment,
    required this.expense,
    required this.refund,
    required this.total,
    required this.date,
    this.openingBalance = 0,
    this.closingBalance = -1,
    this.openingBalanceSet = false,
  });

  bool get isClosed => closingBalance >= 0;
  bool get needsOpeningBalance => !openingBalanceSet && !isClosed;

  /// Solde théorique = fond ouverture + encaissements - dépenses - remboursements
  int get theoreticalBalance => openingBalance + payment - expense - refund;

  /// Écart = comptage physique - solde théorique (seulement si clôturée)
  int get gap => isClosed ? closingBalance - theoreticalBalance : 0;

  Cashier copyWith({
    int? id,
    String? number,
    int? payment,
    int? expense,
    int? refund,
    int? total,
    DateTime? date,
    int? openingBalance,
    int? closingBalance,
    bool? openingBalanceSet,
  }) {
    return Cashier(
      id: id ?? this.id,
      number: number ?? this.number,
      payment: payment ?? this.payment,
      expense: expense ?? this.expense,
      refund: refund ?? this.refund,
      total: total ?? this.total,
      date: date ?? this.date,
      openingBalance: openingBalance ?? this.openingBalance,
      closingBalance: closingBalance ?? this.closingBalance,
      openingBalanceSet: openingBalanceSet ?? this.openingBalanceSet,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'number': number,
      'payment': payment,
      'expense': expense,
      'refund': refund,
      'total': total,
      'date': date.millisecondsSinceEpoch,
      'openingBalance': openingBalance,
      'closingBalance': closingBalance,
      'openingBalanceSet': openingBalanceSet ? 1 : 0,
    };
  }

  static int _n(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString()) ?? 0;
  }

  factory Cashier.fromMap(Map<dynamic, dynamic> map) {
    return Cashier(
      id: _n(map['id']),
      number: (map['number'] ?? '') as String,
      payment: _n(map['payment']),
      expense: _n(map['expense']),
      refund: _n(map['refund']),
      total: _n(map['total']),
      date: DateTime.fromMillisecondsSinceEpoch(_n(map['date'])),
      openingBalance: _n(map['openingBalance']),
      closingBalance: map['closingBalance'] != null ? _n(map['closingBalance']) : -1,
      openingBalanceSet: _n(map['openingBalanceSet']) == 1,
    );
  }

  @override
  List<Object> get props => [id, number, payment, expense, refund, total, date, openingBalance, closingBalance, openingBalanceSet];
}
