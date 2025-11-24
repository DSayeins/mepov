// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

class SaleItem extends Equatable {
  final int id;
  final int productId;
  final int saleId;
  final int quantity;

  const SaleItem({required this.id, required this.productId, required this.saleId, required this.quantity});

  SaleItem copyWith({int? id, int? productId, int? saleId, int? quantity}) {
    return SaleItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      saleId: saleId ?? this.saleId,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'productId': productId, 'saleId': saleId, 'quantity': quantity};
  }

  factory SaleItem.fromMap(Map<dynamic, dynamic> map) {
    return SaleItem(
      id: (map['id'] ?? 0) as int,
      productId: (map['productId'] ?? 0) as int,
      saleId: (map['saleId'] ?? 0) as int,
      quantity: (map['quantity'] ?? 0) as int,
    );
  }

  @override
  List<Object> get props => [id, productId, saleId, quantity];
}
