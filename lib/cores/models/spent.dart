class Spent {
  final int? id;
  final int cashRegisterId;
  final int amount;
  final DateTime date;
  final String description;

  Spent(
      {this.id = 0,
      required this.cashRegisterId,
      required this.amount,
      required this.date,
      required this.description});

  Spent copyWith({
    int? id,
    int? cashRegisterId,
    int? amount,
    DateTime? date,
    String? description,
  }) {
    return Spent(
      id: id ?? this.id,
      cashRegisterId: cashRegisterId ?? this.cashRegisterId,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cash_register_id': cashRegisterId,
      'amount': amount,
      'date': date,
      'description': description,
    };
  }

  factory Spent.fromMap(Map<String, dynamic> map) {
    return Spent(
      id: int.parse(map['id']),
      cashRegisterId: int.parse(map['cash_register_id']),
      amount: int.parse(map['amount']),
      date: DateTime.parse(map['date']),
      description: map['description'] as String,
    );
  }
}
