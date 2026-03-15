// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

class SaleItem extends Equatable {
  final int id;
  final int productId;
  final int saleId;
  final int quantity;
  final String? name;
  final int? price;   // prix unitaire (JOIN products, non stocké dans la table)
  final int? discount;
  final int brut;     // prix unitaire × quantité au moment de la vente
  final int net;      // brut - discount
  // Quantité déjà remboursée (calculée par SQL lors du flux remboursement)
  final int refundedQty;

  const SaleItem({
    required this.id,
    required this.productId,
    required this.saleId,
    required this.quantity,
    this.name,
    this.price,
    this.discount,
    this.brut = 0,
    this.net = 0,
    this.refundedQty = 0,
  });

  SaleItem copyWith({int? id, int? productId, int? saleId, int? quantity, int? discount, int? brut, int? net}) {
    return SaleItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      saleId: saleId ?? this.saleId,
      quantity: quantity ?? this.quantity,
      discount: discount ?? this.discount,
      brut: brut ?? this.brut,
      net: net ?? this.net,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'productId': productId,
      'saleId': saleId,
      'quantity': quantity,
      'discount': discount ?? 0,
      'brut': brut,
      'net': net,
    };
  }

  factory SaleItem.fromMap(Map<dynamic, dynamic> map) {
    return SaleItem(
      id: _n(map['id']),
      productId: _n(map['productId']),
      saleId: _n(map['saleId']),
      quantity: _n(map['quantity']),
      name: map['name'] as String?,
      price: _n(map['price']),
      discount: _n(map['discount']),
      brut: _n(map['brut']),
      net: _n(map['net']),
      refundedQty: _n(map['already_refunded']),
    );
  }

  /// Conversion numérique sûre : gère int, double, String, Decimal, BigInt…
  static int _n(dynamic v, [int fallback = 0]) {
    if (v == null) return fallback;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? fallback;
  }

  int get total => net > 0 ? net : ((price ?? 0) * quantity - (discount ?? 0));

  /// Quantité encore remboursable (0 = entièrement remboursé)
  int get remainingQty => (quantity - refundedQty).clamp(0, quantity);

  @override
  List<Object> get props => [id, productId, saleId, quantity];
}
