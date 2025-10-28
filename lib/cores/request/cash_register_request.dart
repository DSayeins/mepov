import 'package:mepov/cores/models/cash_register.dart';
import 'package:mepov/cores/models/detail_data_to_export.dart';
import 'package:mepov/cores/config/request/request.dart';

class CashRegisterRequest {
  final _request = Request('cash_registers');

  Future<void> store(CashRegister register) async {
    await _request.store(
      columns: [
        'number=:number',
        'date=:date',
        'amount=:amount',
        'spent=:spent',
      ],
      params: register.toMap(),
    );
  }

  Future<void> update(CashRegister register) async {
    await _request.update(
      columns: [
        'number=:number',
        'date=:date',
        'amount=:amount',
        'spent=:spent',
      ],
      condition: 'id=:id',
      params: register.toMap(),
    );
  }

  Future<CashRegister?> getLast() async {
    final map = await _request.getOne(
      orderBy: 'id desc',
    );

    if (map == null) return null;

    return CashRegister.fromMap(map);
  }

  Future<List<CashRegister>> getAll() async {
    final list = await _request.getAll(
      orderBy: 'date desc',
    );

    return list.map((map) => CashRegister.fromMap(map)).toList();
  }

  Future<List<DetailDataToExport>> getAllDetail(
      DateTime? start, DateTime? end) async {
    String? conditions = '';

    if (start != null && end == null) {
      conditions += 'cash_registers.date >= :start';
    } else if (start == null && end != null) {
      conditions += 'cash_registers.date <= :end';
    } else if (start != null && end != null) {
      conditions += 'cash_registers.date between :start and :end';
    } else {
      conditions = null;
    }

    final list = await _request.getAll(
      columns: [
        'products.name as product',
        'sum(carts.quantity) as quantity',
        'sum(carts.total) as amount',
      ],
      innerJoins: [
        'inner join payments on cash_registers.id=payments.cash_register_id',
        'inner join carts on payments.id=carts.payment_id',
        'inner join products on carts.product_id=products.id'
      ],
      conditions: conditions,
      groupBy: 'product',
      params: {
        'start': start,
        'end': end,
      },
    );

    return list.map((e) => DetailDataToExport.fromMap(e)).toList();
  }
}
