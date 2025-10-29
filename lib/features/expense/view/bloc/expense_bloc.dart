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
    on<ExpenseGetAllEvent>((event, emit) async {
      try {
        emit(ExpenseLoaded());
        expenses = await _controller.getAll();
        emit(ExpenseDisplayList(expenses));
      } on CustomException catch (e) {
        emit(ExpenseCatchException(e.message));
      }
    });

    on<ExpenseAddEvent>((event, emit) async {
      try {
        emit(ExpenseLoaded());
        await _controller.store(event.expense);
        expenses = await _controller.getAll();
        emit(ExpenseDisplayList(expenses));
      } on CustomException catch (e) {
        emit(ExpenseCatchException(e.message));
      }
    });

    on<ExpenseDeleteEvent>((event, emit) async {
      try {
        emit(ExpenseLoaded());
        await _controller.delete(event.id);
        expenses = await _controller.getAll();
        emit(ExpenseDisplayList(expenses));
      } on CustomException catch (e) {
        emit(ExpenseCatchException(e.message));
      }
    });

    on<ExpenseExportEvent>((event, emit) async {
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

        var headerStyle = CellStyle(
          bold: true,
          fontSize: 18,
        );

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
        emit(ExpenseCatchException(e.message));
      }
    });

    on<ExpenseGetAllByCasherEvent>((event, emit) async {
      emit(ExpenseLoaded());
      expenses = await _controller.getAllByCasher(event.id);
      emit(ExpenseDisplayList(expenses));
    });

    on<ExpenseSearchEvent>((event, emit) {
      final search = expenses
          .where((spent) => spent.description
              .toLowerCase()
              .contains(event.value.toLowerCase()))
          .toList();

      emit(ExpenseSearchState(search));
    });
  }
}
