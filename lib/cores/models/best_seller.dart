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
      name: (map['name'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      quantity: _n(map['quantity']),
    );
  }

  static int _n(dynamic v, [int fallback = 0]) {
    if (v == null) return fallback;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? fallback;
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
