import 'package:mepov/cores/config/request/base_request.dart';
import 'package:mepov/cores/models/customer.dart';

// ─────────────────────────────────────────────
//  CUSTOMER REQUEST
//  Gestion des clients en base de données
// ─────────────────────────────────────────────

class CustomerRequest extends BaseRequest<Customer> {
  CustomerRequest() : super(table: 'customers', fromMap: Customer.fromMap);

  // ───────────────────────────────────────────
  //  GET CUSTOMER BY NAME AND PHONE
  // ───────────────────────────────────────────

  Future<Customer?> getCustomerByNameAndPhone(String firstname, String lastname, String phone) async {
    return run((db) async {
      final result = await db.getOne(
        table: table,
        where: {
          'firstname': firstname,
          'lastname': lastname,
          'phone': phone,
        },
      );
      return result.isNotEmpty ? Customer.fromMap(result) : null;
    });
  }

  // ───────────────────────────────────────────
  //  GET CUSTOMER BY EXISTING OBJECT
  // ───────────────────────────────────────────

  Future<Customer?> getCustomer(Customer customer) async {
    return getCustomerByNameAndPhone(customer.firstname, customer.lastname, customer.phone);
  }
}
