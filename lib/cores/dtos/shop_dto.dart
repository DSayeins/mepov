import 'package:mepov/cores/models/shop.dart';

class ShopDto {
  const ShopDto({required this.id, required this.name});

  final int id;
  final String name;

  factory ShopDto.fromMap(Map<String, dynamic> map) => ShopDto(
    id: map['id'] as int,
    name: map['name'] as String,
  );

  Shop toModel() => Shop(id: id, name: name);
}
