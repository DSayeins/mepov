class ExpenseDto {
  const ExpenseDto({
    this.id,
    required this.amount,
    required this.description,
    required this.category,
    required this.date,
  });

  final int? id;
  final int amount;
  final String description;
  final String category;
  final DateTime date;

  Map<String, dynamic> toMap() => {
    'amount':      amount,
    'description': description,
    'category':    category,
    'date':        date.toIso8601String(),
  };
}
