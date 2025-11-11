import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/customer.dart';
import 'package:mepov/cores/request/customer_request.dart';

class CustomerController {
  Future<List<Customer>> getCustomers() async {
    return await CustomerRequest.getAll();
  }

  Future<void> store(Customer customer) async {
    final isset = await CustomerRequest.getCustomer(customer);

    if (isset != null) {
      throw CustomException(message: AppText.issetData);
    }

    await CustomerRequest.store(customer);
  }

  Future<void> update(Customer customer) async {
    final isset = await CustomerRequest.getCustomer(customer);

    if (isset != null && isset.id != customer.id) {
      throw CustomException(message: AppText.issetData);
    }

    await CustomerRequest.update(customer);
  }

  Future<void> delete(int id) async {
    await CustomerRequest.delete(id);
  }
}
