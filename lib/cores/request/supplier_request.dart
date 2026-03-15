import 'package:mepov/cores/config/request/base_request.dart';
import 'package:mepov/cores/models/supplier.dart';

class SupplierRequest extends BaseRequest<Supplier> {
  SupplierRequest() : super(table: 'suppliers', fromMap: Supplier.fromMap);

  Future<List<Supplier>> search(String query) async {
    return rawQuery("SELECT * FROM `$table` WHERE name LIKE ? ORDER BY name ASC", ['%$query%']);
  }
}
