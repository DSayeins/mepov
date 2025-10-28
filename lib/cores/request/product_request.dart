import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/config/request/request.dart';

class ProductRequest {
  final _request = Request('products');

  Future<List<Product>> getAll() async {
    final list = await _request.getAll();
    return list.map((map) => Product.fromMap(map)).toList();
  }

  Future<void> update(Product product) async {
    await _request.update(
      columns: [
        'name=:name',
        'description=:description',
        'price=:price',
      ],
      condition: 'id=:id',
      params: product.toMap(),
    );
  }

  Future<void> store(Product product) async {
    await _request.store(
      columns: [
        'name=:name',
        'description=:description',
        'price=:price',
      ],
      params: product.toMap(),
    );
  }

  Future<Product?> getSame(Product product) async {
    final map = await _request.getOne(
      conditions: 'name=:name and description=:description and price=:price',
      params: product.toMap(),
    );

    if (map == null) return null;

    return Product.fromMap(map);
  }

  Future<Product> getById(int id) async {
    final map = await _request.getOne(
      conditions: 'id=:id',
      params: {'id': id},
    );

    return Product.fromMap(map!);
  }

  Future<Product> getLast() async {
    final map = await _request.getOne(
      orderBy: 'id desc',
    );

    return Product.fromMap(map!);
  }

  Future<void> delete(int id) async {
    await _request.delete(
      condition: 'id=:id',
      params: {'id': id},
    );
  }
}
