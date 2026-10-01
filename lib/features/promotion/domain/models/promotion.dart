import 'package:equatable/equatable.dart';

enum DiscountType { percentage, fixed }

class Promotion extends Equatable {
  const Promotion({
    required this.id,
    required this.productIds,
    required this.productNames,
    required this.type,
    required this.value,
    required this.startDate,
    required this.endDate,
    required this.createdAt,
  });

  final String id;
  final List<String> productIds;
  final List<String> productNames;
  final DiscountType type;
  final int value;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime createdAt;

  bool get isActive {
    final now = DateTime.now();
    return now.isAfter(startDate) && now.isBefore(endDate);
  }

  bool get isExpired  => DateTime.now().isAfter(endDate);
  bool get isUpcoming => DateTime.now().isBefore(startDate);

  int discountAmount(int unitPrice) {
    if (type == DiscountType.percentage) {
      return (unitPrice * value / 100).round();
    }
    return value.clamp(0, unitPrice);
  }

  @override
  List<Object?> get props => [id, productIds, type, value, startDate, endDate];
}
