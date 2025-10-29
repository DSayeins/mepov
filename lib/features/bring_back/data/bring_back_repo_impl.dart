import 'package:mepov/cores/models/bring_back.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/models/stock_history.dart';
import 'package:mepov/cores/request/bring_back_request.dart';
import 'package:mepov/cores/request/cashier_request.dart';
import 'package:mepov/cores/request/expense_request.dart';
import 'package:mepov/cores/request/stock_history_request.dart';
import 'package:mepov/cores/request/stock_request.dart';
import 'package:mepov/features/bring_back/domain/repository/bring_back_repo.dart';

class BringBackRepoImpl extends BringBackRepo {
  final bringBackRequest = BringBackRequest();
  final stockRequest = StockRequest();
  final historyRequest = StockHistoryRequest();
  final spentRequest = ExpenseRequest();
  final cashRegisterRequest = CashRegisterRequest();

  @override
  Future<List<BringBack>> getAll() async {
    return await bringBackRequest.getAll();
  }

  @override
  Future<BringBack> getById(int id) {
    // TODO: implement getById
    throw UnimplementedError();
  }

  @override
  Future<void> store(BringBack bringBack) async {
    final stock = await stockRequest.getByProduct(bringBack.productId);

    await stockRequest.update(
      stock.copyWith(quantity: (stock.quantity + bringBack.quantity)),
    );

    await historyRequest.store(StockHistory(
      stockId: stock.id,
      quantity: bringBack.quantity,
      title: "Retour",
      date: DateTime.now(),
    ));

    final cashRegister = await cashRegisterRequest.getLast();

    await spentRequest.store(Expense(
      cashRegisterId: cashRegister!.id!,
      amount: bringBack.amount,
      date: DateTime.now(),
      description: "Retour produit",
    ));

    await cashRegisterRequest.update(
      cashRegister.copyWith(
          amount: (cashRegister.amount - bringBack.amount),
          spent: (cashRegister.spent + bringBack.amount)),
    );

    await bringBackRequest.store(bringBack);
  }

  @override
  Future<void> update(BringBack bringBack) {
    // TODO: implement update
    throw UnimplementedError();
  }

  @override
  Future<void> delete(int id) {
    // TODO: implement delete
    throw UnimplementedError();
  }
}
