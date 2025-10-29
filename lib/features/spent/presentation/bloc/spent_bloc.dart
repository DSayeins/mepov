import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/features/spent/domain/usecases/spent_delete.dart';
import 'package:mepov/features/spent/domain/usecases/spent_get_all.dart';
import 'package:mepov/features/spent/domain/usecases/spent_get_all_by_casher.dart';
import 'package:mepov/features/spent/domain/usecases/spent_store.dart';
import 'package:meta/meta.dart';
import 'package:path_provider/path_provider.dart';

part 'spent_event.dart';
part 'spent_state.dart';

class SpentBloc extends Bloc<SpentEvent, SpentState> {
  final SpentGetAll _getAll;
  final SpentStore _store;
  final SpentDelete _delete;
  final SpentGetAllByCasher _allByCasher;

  List<Expense> spends = [];

  SpentBloc({getAll, store, delete, allByCasher})
      : _getAll = getAll,
        _store = store,
        _delete = delete,
        _allByCasher = allByCasher,
        super(SpentInitial()) {
    on<SpentGetAllEvent>((event, emit) async {
      try {
        emit(SpentLoaded());
        spends = await _getAll();
        emit(SpentDisplayList(spends));
      } on CustomException catch (e) {
        emit(SpentCatchException(e.message));
      }
    });
    on<SpentAddEvent>((event, emit) async {
      try {
        emit(SpentLoaded());
        await _store(event.spent);
        spends = await _getAll();
        emit(SpentDisplayList(spends));
      } on CustomException catch (e) {
        emit(SpentCatchException(e.message));
      }
    });
    on<SpentDeleteEvent>((event, emit) async {
      try {
        emit(SpentLoaded());
        await _delete(event.id);
        spends = await _getAll();
        emit(SpentDisplayList(spends));
      } on CustomException catch (e) {
        emit(SpentCatchException(e.message));
      }
    });
    on<SpentExportEvent>((event, emit) async {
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
        for (var spent in spends) {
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
        emit(SpentCatchException(e.message));
      }
    });
    on<SpentGetAllByCasherEvent>((event, emit) async {
      emit(SpentLoaded());
      spends = await _allByCasher(event.id);
      emit(SpentDisplayList(spends));
    });
    on<SpentSearchEvent>((event, emit) {
      final search = spends
          .where((spent) => spent.description
              .toLowerCase()
              .contains(event.value.toLowerCase()))
          .toList();

      emit(SpentSearchState(search));
    });
  }
}
