// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

/// Statuts d'un bon de commande fournisseur.
enum PurchaseOrderStatus {
  pending, // en attente de réception
  received, // réceptionné (stock mis à jour)
}

class PurchaseOrder extends Equatable {
  const PurchaseOrder({
    required this.id,
    required this.supplierId,
    required this.supplierName,
    required this.date,
    required this.status,
    required this.totalAmount,
    this.notes = '',
  });

  final int id;
  final int supplierId;
  final String supplierName;
  final DateTime date;
  final PurchaseOrderStatus status;
  final int totalAmount;
  final String notes;

  bool get isPending => status == PurchaseOrderStatus.pending;
  bool get isReceived => status == PurchaseOrderStatus.received;

  PurchaseOrder copyWith({
    int? id,
    int? supplierId,
    String? supplierName,
    DateTime? date,
    PurchaseOrderStatus? status,
    int? totalAmount,
    String? notes,
  }) {
    return PurchaseOrder(
      id: id ?? this.id,
      supplierId: supplierId ?? this.supplierId,
      supplierName: supplierName ?? this.supplierName,
      date: date ?? this.date,
      status: status ?? this.status,
      totalAmount: totalAmount ?? this.totalAmount,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() => {
    'supplierId': supplierId,
    'supplierName': supplierName,
    'date': date.millisecondsSinceEpoch,
    'status': status.index,
    'totalAmount': totalAmount,
    'notes': notes,
  };

  factory PurchaseOrder.fromMap(Map<dynamic, dynamic> map) {
    final statusIndex = (map['status'] as num?)?.toInt() ?? 0;
    return PurchaseOrder(
      id: (map['id'] as num?)?.toInt() ?? 0,
      supplierId: (map['supplierId'] as num?)?.toInt() ?? 0,
      supplierName: (map['supplierName'] ?? '') as String,
      date: DateTime.fromMillisecondsSinceEpoch((map['date'] as num?)?.toInt() ?? 0),
      status: PurchaseOrderStatus.values[statusIndex.clamp(0, PurchaseOrderStatus.values.length - 1)],
      totalAmount: (map['totalAmount'] as num?)?.toInt() ?? 0,
      notes: (map['notes'] ?? '') as String,
    );
  }

  @override
  List<Object> get props => [id, supplierId, supplierName, date, status, totalAmount, notes];
}
