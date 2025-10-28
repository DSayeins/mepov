import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/constantes/custom_convert.dart';
import 'package:mepov/cores/models/cash_register.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/models/spent.dart';
import 'package:mepov/features/cash_register/domain/usecases/cash_register_get_all.dart';
import 'package:mepov/features/cash_register/domain/usecases/cash_register_get_details_for_export.dart';
import 'package:mepov/features/cash_register/domain/usecases/cash_register_get_last.dart';
import 'package:mepov/features/cash_register/domain/usecases/cash_register_get_payments.dart';
import 'package:mepov/features/cash_register/domain/usecases/cash_register_get_spends.dart';
import 'package:mepov/features/cash_register/domain/usecases/cash_register_store.dart';
import 'package:meta/meta.dart';
import 'package:path_provider/path_provider.dart';

part 'cash_register_event.dart';
part 'cash_register_state.dart';

class CashRegisterBloc extends Bloc<CashRegisterEvent, CashRegisterState> {
  List<CashRegister> cashRegisters = [];
  List<Spent> spends = [];
  List<Payment> payments = [];

  final CashRegisterGetAll _getAll;
  final CashRegisterStore _store;
  final CashRegisterGetLast _getLast;
  final CashRegisterGetDetailsForExport _detailsForExport;
  final CashRegisterGetSpends _getSpends;
  final CashRegisterGetPayments _getPayments;

  CashRegisterBloc(
    this._getAll,
    this._store,
    this._getLast,
    this._detailsForExport,
    this._getSpends,
    this._getPayments,
  ) : super(CashRegisterInitial()) {
    on<CashRegisterFetchListEvent>((event, emit) async {
      try {
        emit(CashRegisterLoad());
        cashRegisters = await _getAll();

        int total = 0;
        int spent = 0;

        for (var register in cashRegisters) {
          total += register.amount;
          spent += register.spent;
        }
        emit(CashRegisterUpdated(cashRegisters, {
          'total': total,
          'spent': spent,
        }));
      } on CustomException catch (e) {
        emit(CashRegisterError(e.message));
      }
    });
    on<CashRegisterGetLastEvent>((event, emit) async {
      try {
        final cashRegister = await _getLast();
        emit(CashRegisterFetchLast(cashRegister!));
      } on CustomException {}
    });
    on<CashRegisterExportExcel>((event, emit) async {
      try {
        var documentDirectory = await getApplicationDocumentsDirectory();

        var filePath = await FilePicker.platform.saveFile(
          fileName: "${Convert.fromDateToString(DateTime.now())} Liste des caisses.xlsx",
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

        emit(CashRegisterSuccess("Exportation terminée"));
      } on CustomException catch (e) {
        emit(CashRegisterError(e.message));
      }
    });
    on<CashRegisterGetSpendsAndPaymentsEvent>(
      (event, emit) async {
        try {
          spends = await _getSpends(event.cashRegisterId);
          payments = await _getPayments(event.cashRegisterId);

          emit(CashRegisterGetSpendsAndPaymentState(
            spends: spends,
            payments: payments,
          ));
        } on CustomException catch (e) {
          emit(CashRegisterError(e.message));
        }
      },
    );
  }
}
