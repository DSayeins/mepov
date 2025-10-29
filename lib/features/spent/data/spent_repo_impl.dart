import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/request/cashier_request.dart';
import 'package:mepov/cores/request/spent_request.dart';
import 'package:mepov/features/spent/domain/repository/spent_repo.dart';

class SpentRepoImpl extends SpentRepo {
  final cashRegisterRequest = CashRegisterRequest();
  final spentRequest = SpentRequest();

  @override
  Future<List<Expense>> getAll() async {
    return await spentRequest.getAll();
  }

  @override
  Future<void> store(Expense spent) async {
    final cashRegister = await cashRegisterRequest.getLast();

    if (cashRegister == null) {
      throw CustomException(message: "Veuillez créer une caisse");
    }

    await cashRegisterRequest.update(
      cashRegister.copyWith(
        spent: cashRegister.spent + spent.amount,
        amount: cashRegister.amount - spent.amount,
      ),
    );

    await spentRequest.store(spent.copyWith(cashRegisterId: cashRegister.id));
  }

  @override
  Future<void> delete(int id) async {
    final register = await cashRegisterRequest.getLast();

    if (register == null) {
      throw CustomException(message: "Veuillez créer une caisse");
    }

    final spent = await spentRequest.getById(id);

    if (spent == null) {
      throw CustomException(
          message: "Impossible, d'effectuer cette opération.");
    }

    await cashRegisterRequest.update(
      register.copyWith(
        spent: (register.spent - spent.amount),
        amount: (register.amount + spent.amount),
      ),
    );

    await spentRequest.delete(id);
  }

  @override
  Future<List<Expense>> getAllByCasher(int id) {
    return spentRequest.getAllByCashier(id);
  }
}
