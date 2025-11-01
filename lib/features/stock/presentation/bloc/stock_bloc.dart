import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/stock.dart';
import 'package:mepov/cores/models/stock_data.dart';
import 'package:mepov/features/stock/controller/stock_controller.dart';
import 'package:path_provider/path_provider.dart';

part 'stock_event.dart';
part 'stock_state.dart';

class StockBloc extends Bloc<StockEvent, StockState> {
  final StockController _controller;

  List<StockData> stocks = [];
  List<StockData> search = [];
  String query = '';

  StockBloc(this._controller) : super(StockInitial()) {
    on<StockGetList>(_onStockGetList);
    on<StockAdd>(_onStockAdd);
    on<StockExportToExcel>(_onExportToExcel);
    on<StockRetrieve>(_onStockRetrieve);
    on<StockUpdate>(_onStockUpdate);

    on<StockSearch>((event, emit) {
      query = event.value;

      search = stocks
          .where(
              (stock) => stock.name.toLowerCase().contains(query.toLowerCase()))
          .toList();

      emit(StockProvideData(stocks: search));
    });
  }

  Future<void> _onStockGetList(StockGetList event, Emitter emit) async {
    try {
      emit(StockLoad());
      stocks = await _controller.getAll();
      _search(value: query);
      emit(StockProvideData(stocks: search));
    } on CustomException catch (e) {
      emit(StockError(message: e.message));
    }
  }

  Future<void> _onExportToExcel(StockExportToExcel event, Emitter emit) async {
    try {
      var documentDirectory = await getApplicationDocumentsDirectory();

      var filePath = await FilePicker.platform.saveFile(
        fileName:
            "${Convert.dateToString(DateTime.now())} Liste des stocks.xlsx",
        initialDirectory: documentDirectory.path,
      );

      if (filePath == null) {
        return;
      }

      var excel = Excel.createExcel();

      var sheet = excel['liste'];

      excel.delete("Sheet1");

      sheet.appendRow([
        TextCellValue(''),
        TextCellValue('Produit'),
        TextCellValue('Quantité'),
        TextCellValue('P. unitaire'),
      ]);

      int cpt = 1;

      for (final stock in stocks) {
        sheet.appendRow([
          IntCellValue(cpt),
          TextCellValue(stock.name),
          IntCellValue(stock.quantity),
          IntCellValue(stock.price),
        ]);

        cpt++;
      }

      var bytes = excel.save(fileName: filePath);

      var file = File(filePath);

      file.createSync(recursive: true);
      file.writeAsBytesSync(bytes!);

      emit(StockSuccess());
    } catch (e) {
      emit(StockError(message: e.toString()));
    }
  }

  Future<void> _onStockRetrieve(StockRetrieve event, Emitter emit) async {
    try {
      emit(StockLoad());
      await _controller.retrieveQuantity(event.stockData, event.map);
      emit(StockSuccess());
    } on CustomException catch (e) {
      emit(StockError(message: e.message));
    }
  }

  Future<void> _onStockAdd(StockAdd event, Emitter emit) async {
    try {
      emit(StockLoad());
      await _controller.addQuantity(event.stockData, event.data);
      emit(StockSuccess());
    } on CustomException catch (e) {
      emit(StockError(message: e.message));
    }
  }

  Future<void> _onStockUpdate(StockUpdate event, Emitter emit) async {
    try {
      emit(StockProcess());
      await _controller.update(event.stockData.toStock());
      emit(StockSuccess());
    } on CustomException catch (e) {
      emit(StockError(message: e.message));
    }
  }

  Future<void> _search({required String value}) async {
    search = stocks
        .where(
            (stock) => stock.name.toLowerCase().contains(value.toLowerCase()))
        .toList();
  }
}
