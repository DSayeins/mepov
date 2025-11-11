part of 'expense_bloc.dart';

sealed class ExpenseEvent {}

final class ExpenseGetAll extends ExpenseEvent {}

final class ExpenseStore extends ExpenseEvent {
  final Map<String, dynamic> map;

  ExpenseStore(this.map);
}

final class ExpenseUpdate extends ExpenseEvent {
  final Map<String, dynamic> map;

  ExpenseUpdate(this.map);
}

final class ExpenseDelete extends ExpenseEvent {
  final int id;

  ExpenseDelete(this.id);
}

final class ExpenseExportToExcel extends ExpenseEvent {}

final class ExpenseGetAllByCasher extends ExpenseEvent {
  final int id;

  ExpenseGetAllByCasher(this.id);
}

final class ExpenseSearch extends ExpenseEvent {
  final String value;

  ExpenseSearch(this.value);
}
