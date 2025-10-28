class Payment {
  final int? id;
  final int cashRegisterId;
  final int amount;
  final DateTime date;

  Payment(this.id, this.cashRegisterId, this.amount, this.date);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cash_register_id': cashRegisterId,
      'amount': amount,
      'date': date,
    };
  }

  static Payment fromMap(Map<String, dynamic> map) {
    return Payment(
      int.parse(map['id']),
      int.parse(map['cash_register_id']),
      int.parse(map['amount']),
      DateTime.parse(map['date']),
    );
  }
}
