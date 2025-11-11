import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/request/cashier_request.dart';
import 'package:mepov/cores/request/expense_request.dart';

class ExpenseController {
  Future<List<Expense>> getAll() async {
    return await ExpenseRequest.getAll();
  }

  Future<void> store(Expense spent) async {
    final cashRegister = await CashierRequest.getLast();

    if (cashRegister == null) {
      throw CustomException(message: "Veuillez créer une caisse");
    }

    await CashierRequest.update(
      cashRegister.copyWith(
        expense: cashRegister.expense + spent.amount,
        amount: cashRegister.amount - spent.amount,
      ),
    );

    await ExpenseRequest.store(
        spent.copyWith(cashierId: cashRegister.id, date: DateTime.now()));
  }

  Future<void> update(Expense spent) async {
    final cashRegister = await CashierRequest.getLast();

    if (cashRegister == null) {
      throw CustomException(message: "Veuillez créer une caisse");
    }

    await CashierRequest.update(
      cashRegister.copyWith(
        expense: cashRegister.expense + spent.amount,
        amount: cashRegister.amount - spent.amount,
      ),
    );

    await ExpenseRequest.store(
        spent.copyWith(cashierId: cashRegister.id, date: DateTime.now()));
  }

  Future<void> delete(int id) async {
    final cashier = await CashierRequest.getLast();

    if (cashier == null) {
      throw CustomException(message: "Veuillez créer une caisse");
    }

    final expense = await ExpenseRequest.getById(id);

    if (expense == null) {
      throw CustomException(
          message: "Impossible, d'effectuer cette opération.");
    }

    await CashierRequest.update(
      cashier.copyWith(
        expense: (cashier.expense - expense.amount),
        amount: (cashier.amount + expense.amount),
      ),
    );

    await ExpenseRequest.delete(id);
  }

  Future<List<Expense>> getAllByCasher(int id) {
    return ExpenseRequest.getAllByCashier(id);
  }
}
