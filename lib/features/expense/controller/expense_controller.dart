import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/request/cashier_request.dart';
import 'package:mepov/cores/request/expense_request.dart';

class ExpenseController {
  Future<List<Expense>> getAll() async {
    return await ExpenseRequest.getAll();
  }

  Future<void> store(Expense expense) async {
    final cashier = await CashierRequest.getLast();

    await CashierRequest.update(
      cashier.copyWith(expense: cashier.expense + expense.amount, total: cashier.total - expense.amount),
    );

    await ExpenseRequest.store(expense.copyWith(cashierId: cashier.id, date: DateTime.now()));
  }

  Future<void> update(Expense expense) async {
    final cashier = await CashierRequest.getLast();

    await CashierRequest.update(
      cashier.copyWith(expense: cashier.expense + expense.amount, total: cashier.total - expense.amount),
    );

    await ExpenseRequest.store(expense.copyWith(cashierId: cashier.id, date: DateTime.now()));
  }

  Future<void> delete(int id) async {
    final cashier = await CashierRequest.getLast();

    final expense = await ExpenseRequest.getById(id);

    if (expense == null) {
      throw CustomException(message: "Impossible, d'effectuer cette opération.");
    }

    await CashierRequest.update(
      cashier.copyWith(expense: (cashier.expense - expense.amount), total: (cashier.total + expense.amount)),
    );

    await ExpenseRequest.delete(id);
  }

  Future<List<Expense>> getAllByCasher(int id) {
    return ExpenseRequest.getAllByCashier(id);
  }
}
