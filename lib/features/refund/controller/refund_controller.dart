import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/refund.dart';
import 'package:mepov/cores/request/refund_request.dart';

class RefundController {
  Future<List<Refund>> getAll() async {
    return await RefundRequest.getAll();
  }

  Future<Refund> getById(int id) async {
    final refund = await RefundRequest.getById(id);

    if (refund == null) {
      throw CustomException(message: AppText.noDataFound);
    }

    return refund;
  }

  Future<void> store(Refund refund) async {
    // on enregistre le remboursement demander
    final id = await RefundRequest.store(refund);
  }

  Future<void> update(Refund refund) async {
    await RefundRequest.update(refund);
  }

  Future<void> delete(int id) async {
    await RefundRequest.delete(id);
  }
}
