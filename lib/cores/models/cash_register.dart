class CashRegister {
  final int? id;
  final String number;
  final DateTime date;
  final int amount;
  final int spent;

  CashRegister(
      {required this.id,
      required this.number,
      required this.date,
      required this.amount,
      required this.spent});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'number': number,
      'date': date,
      'amount': amount,
      'spent': spent,
    };
  }

  factory CashRegister.fromMap(Map<String, dynamic> map) {
    return CashRegister(
      id: int.parse(map['id'] ?? 0),
      number: map['number'] ?? '',
      date: DateTime.parse(map['date'] ?? DateTime.now()),
      amount: int.parse(map['amount'] ?? 0),
      spent: int.parse(map['spent'] ?? 0),
    );
  }

  CashRegister copyWith({
    int? id,
    String? number,
    DateTime? date,
    int? amount,
    int? spent,
  }) {
    return CashRegister(
      id: id ?? this.id,
      number: number ?? this.number,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      spent: spent ?? this.spent,
    );
  }
}
