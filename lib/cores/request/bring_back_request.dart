import 'package:mepov/cores/models/bring_back.dart';
import 'package:mepov/cores/config/request/request.dart';

class BringBackRequest {
  final _request = Request('bring_backs');

  Future<List<BringBack>> getAll() async {
    final list = await _request.getAll(
      columns: [
        'bring_backs.*',
        'products.name as product_name',
        'products.description as product_description',
      ],
      innerJoins: ['inner join products on bring_backs.product_id=products.id'],
      orderBy: 'bring_backs.date',
    );

    return list.map((e) => BringBack.fromMap(e)).toList();
  }

  Future<void> store(BringBack bringBack) async {
    await _request.store(
      columns: [
        'product_id=:product_id',
        'quantity=:quantity',
        'amount=:amount',
        'description=:description',
        'date=:date',
      ],
      params: bringBack.toMap(),
    );
  }

  Future<void> update(BringBack bringBack) async {
    await _request.update(
      columns: [
        'product_id=:product_id',
        'quantity=:quantity',
        'amount=:amount',
        'description=:description',
        'date=:date',
      ],
      condition: 'id=:id',
      params: bringBack.toMap(),
    );
  }

  Future<void> delete(int id) async {
    await _request.delete(
      condition: 'id=:id',
      params: {'id': id},
    );
  }

  Future<BringBack?> getById(int id) async {
    final map = await _request.getOne(
      conditions: 'id=:id',
      params: {'id': id},
    );

    if (map == null) return null;

    return BringBack.fromMap(map);
  }
}
