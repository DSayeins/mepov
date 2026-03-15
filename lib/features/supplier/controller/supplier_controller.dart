import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/supplier.dart';
import 'package:mepov/cores/request/supplier_request.dart';

class SupplierController {
  final _request = SupplierRequest();

  Future<List<Supplier>> getAll() => _request.getAll(order: 'name ASC');

  Future<List<Supplier>> search(String query) => _request.search(query);

  Future<void> create(Supplier supplier) async {
    final existing = await _request.getFirst(where: {'name': supplier.name});
    if (existing != null) throw CustomException(message: 'Un fournisseur avec ce nom existe déjà');
    await _request.store(supplier.toMap());
  }

  Future<void> update(Supplier supplier) async {
    await _request.update(supplier.id, supplier.toMap());
  }

  Future<void> delete(int id) async {
    await _request.delete(id);
  }
}
