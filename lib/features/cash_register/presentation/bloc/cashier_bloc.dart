import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/constantes/custom_convert.dart';
import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/features/cash_register/controller/cashier_controller.dart';
import 'package:path_provider/path_provider.dart';

part 'cashier_event.dart';
part 'cashier_state.dart';

class CashierBloc extends Bloc<CashierEvent, CashierState> {
  List<Cashier> cashRegisters = [];
  List<Expense> spends = [];
  List<Payment> payments = [];

  final CashierController _controller;

  CashierBloc(
    this._controller,
  ) : super(CashierInitial()) {
    on<CashierFetchListEvent>((event, emit) async {
      try {
        emit(CashierLoad());
        cashRegisters = await _getAll();

        int total = 0;
        int spent = 0;

        for (var register in cashRegisters) {
          total += register.amount;
          spent += register.spent;
        }
        emit(CashierUpdated(cashRegisters, {
          'total': total,
          'spent': spent,
        }));
      } on CustomException catch (e) {
        emit(CashierError(e.message));
      }
    });
    on<CashierGetLastEvent>((event, emit) async {
      try {
        final cashRegister = await _getLast();
        emit(CashierFetchLast(cashRegister!));
      } on CustomException {}
    });
    on<CashierExportExcel>((event, emit) async {
      try {
        var documentDirectory = await getApplicationDocumentsDirectory();

        var filePath = await FilePicker.platform.saveFile(
          fileName:
              "${Convert.fromDateToString(DateTime.now())} Liste des caisses.xlsx",
          initialDirectory: documentDirectory.path,
        );

        if (filePath == null) {
          return;
        }

        final data = await _detailsForExport(
          event.start,
          event.end,
        );

        var excel = Excel.createExcel();

        var sheet = excel['liste'];

        excel.delete("Sheet1");

        sheet.appendRow([
          TextCellValue(''),
          TextCellValue('Produit'),
          TextCellValue('Quantité'),
          TextCellValue("Montant"),
        ]);

        int cpt = 1;

        for (var value in data) {
          sheet.appendRow([
            IntCellValue(cpt),
            TextCellValue(value.product),
            IntCellValue(value.quantity),
            IntCellValue(value.amount),
          ]);

          cpt++;
        }

        var bytes = excel.save(fileName: filePath);

        var file = File(filePath);

        file.createSync(recursive: true);
        file.writeAsBytesSync(bytes!);

        emit(CashierSuccess("Exportation terminée"));
      } on CustomException catch (e) {
        emit(CashierError(e.message));
      }
    });

    on<CashierGetSpendsAndPaymentsEvent>(
      (event, emit) async {},
    );
  }

  Future<void> _getSpend(CashierGetSpent event, Emitter emit) async {
    try {
      spends = await _controller.getSpendsByCashier(event.cashRegisterId);
    } on CustomException catch (e) {
      emit(CashierError(e.message));
    }
  }
}
