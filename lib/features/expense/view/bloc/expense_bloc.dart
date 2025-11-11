import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/features/expense/controller/expense_controller.dart';
import 'package:path_provider/path_provider.dart';

part 'expense_event.dart';
part 'expense_state.dart';

class ExpenseBloc extends Bloc<ExpenseEvent, ExpenseState> {
  final ExpenseController _controller;

  List<Expense> expenses = [];

  ExpenseBloc(this._controller) : super(ExpenseInitial()) {
    on<ExpenseGetAll>(_onGetAll);

    on<ExpenseStore>(_onStore);

    on<ExpenseUpdate>(_onUpdate);

    on<ExpenseDelete>(_onDelete);

    on<ExpenseExportToExcel>(_exportExcel);

    on<ExpenseGetAllByCasher>((event, emit) async {
      emit(ExpenseLoad());
      expenses = await _controller.getAllByCasher(event.id);
      emit(ExpenseProvideData(expenses));
    });

    on<ExpenseSearch>((event, emit) {
      final search = expenses
          .where((spent) => spent.description
              .toLowerCase()
              .contains(event.value.toLowerCase()))
          .toList();

      emit(ExpenseSearchState(search));
    });
  }

  Future<void> _onGetAll(ExpenseGetAll event, Emitter emit) async {
    try {
      emit(ExpenseLoad());
      expenses = await _controller.getAll();
      emit(ExpenseProvideData(expenses));
    } on CustomException catch (e) {
      emit(ExpenseFail(e.message));
    }
  }

  Future<void> _onDelete(ExpenseDelete event, Emitter emit) async {
    try {
      emit(ExpenseLoad());
      await _controller.delete(event.id);
      emit(ExpenseDeleted());
    } on CustomException catch (e) {
      emit(ExpenseFail(e.message));
    }
  }

  Future<void> _onStore(ExpenseStore event, Emitter emit) async {
    try {
      emit(ExpenseProcess());
      await _controller.store(Expense.fromMap(event.map));
      emit(ExpenseSuccess());
    } on CustomException catch (e) {
      emit(ExpenseFail(e.message));
    }
  }

  Future<void> _onUpdate(ExpenseUpdate event, Emitter emit) async {
    try {
      emit(ExpenseProcess());
      await _controller.update(Expense.fromMap(event.map));
      emit(ExpenseSuccess());
    } on CustomException catch (e) {
      emit(ExpenseFail(e.message));
    }
  }

  Future<void> _exportExcel(ExpenseExportToExcel event, Emitter emit) async {
    try {
      var documentDirectory = await getApplicationDocumentsDirectory();

      var filePath = await FilePicker.platform.saveFile(
        dialogTitle: "Selectionner un fichier de sortie.",
        initialDirectory: documentDirectory.path,
        fileName:
            "${DateFormat("yy MM dd").format(DateTime.now())} Liste des dépenses.xlsx",
      );

      if (filePath == null) {
        throw CustomException(
            message:
                "Vous devez definir un chemin pour enregistrer votre fichier");
      }

      var excel = Excel.createExcel();

      var sheet = excel['liste des depenses'];

      excel.delete('Sheet1');

      sheet.appendRow([
        TextCellValue(""),
        TextCellValue("Description"),
        TextCellValue("Montant"),
        TextCellValue("Date"),
      ]);

      int cpt = 1;
      for (var spent in expenses) {
        sheet.appendRow(
          [
            IntCellValue(cpt),
            TextCellValue(spent.description),
            IntCellValue(spent.amount),
            DateCellValue.fromDateTime(spent.date)
          ],
        );

        cpt++;
      }

      var bytes = excel.save(fileName: filePath);

      var file = File(filePath);

      file.createSync(recursive: true);
      file.writeAsBytesSync(bytes!);
    } on CustomException catch (e) {
      emit(ExpenseFail(e.message));
    }
  }
}
