// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

// ─────────────────────────────────────────────
//  REFUNDABLE SALE
//  Projection légère pour l'écran de remboursement :
//  vente ou crédit avec infos client optionnelles.
// ─────────────────────────────────────────────

class RefundableSale extends Equatable {
  final int id;
  final String type;
  final int net;
  final DateTime date;
  final String? customerFirstname;
  final String? customerLastname;

  const RefundableSale({
    required this.id,
    required this.type,
    required this.net,
    required this.date,
    this.customerFirstname,
    this.customerLastname,
  });

  String? get customerName {
    if (customerFirstname != null && customerLastname != null) {
      return '$customerFirstname $customerLastname';
    }
    return null;
  }

  bool get isCredit => type == 'crédit';

  factory RefundableSale.fromMap(Map<dynamic, dynamic> map) {
    return RefundableSale(
      id: _n(map['id']),
      type: (map['type'] ?? '') as String,
      net: _n(map['net']),
      date: DateTime.fromMillisecondsSinceEpoch(_n(map['date'])),
      customerFirstname: map['firstname'] as String?,
      customerLastname: map['lastname'] as String?,
    );
  }

  static int _n(dynamic v, [int fallback = 0]) {
    if (v == null) return fallback;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? fallback;
  }

  @override
  List<Object?> get props => [id, type, net, date];
}
