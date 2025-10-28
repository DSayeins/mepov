import 'package:mepov/cores/models/spent.dart';
import 'package:mepov/cores/config/request/request.dart';

class SpentRequest {
  final _request = Request('spends');

  Future<List<Spent>> getAllByCashRegister(int id) async {
    final list = await _request.getAll(
      conditions: 'cash_register_id=:id',
      orderBy: 'id desc',
      params: {'id': id},
    );

    return list.map((map) => Spent.fromMap(map)).toList();
  }

  Future<List<Spent>> getAll() async {
    final list = await _request.getAll(
      orderBy: 'id desc',
    );

    return list.map((map) => Spent.fromMap(map)).toList();
  }

  Future<void> store(Spent spent) async {
    await _request.store(
      columns: [
        'cash_register_id=:cash_register_id',
        'description=:description',
        'amount=:amount',
        'date=:date',
      ],
      params: spent.toMap(),
    );
  }

  Future<void> delete(int id) async {
    await _request.delete(
      condition: 'id=:id',
      params: {'id': id},
    );
  }

  Future<Spent?> getById(int id) async {
    final map = await _request.getOne(
      conditions: 'id=:id',
      params: {'id': id},
    );

    if (map == null) return null;

    return Spent.fromMap(map);
  }
}
