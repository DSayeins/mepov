class BestSeller {
  final String name;
  final String description;
  final int quantity;

  BestSeller({
    required this.name,
    required this.description,
    required this.quantity,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'quantity': quantity,
    };
  }

  factory BestSeller.fromMap(Map<String, dynamic> map) {
    return BestSeller(
      name: map['name'],
      description: map['description'],
      quantity: int.parse(map['quantity']),
    );
  }

  BestSeller copyWith({
    String? name,
    String? description,
    int? quantity,
  }) {
    return BestSeller(
      name: name ?? this.name,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
    );
  }
}
