import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/constantes/custom_convert.dart';
import 'package:mepov/cores/models/stock.dart';
import 'package:mepov/features/stocks/domain/usecases/stock_add.dart';
import 'package:mepov/features/stocks/domain/usecases/stock_get_all.dart';
import 'package:mepov/features/stocks/domain/usecases/stock_retrieve.dart';
import 'package:path_provider/path_provider.dart';

part 'stock_event.dart';
part 'stock_state.dart';

class StockBloc extends Bloc<StockEvent, StockState> {
  final StockGetAll _getAll;
  final StockAdd _add;
  final StockRetrieve _retrieve;

  List<Stock> stocks = [];
  List<Stock> search = [];
  String query = '';

  StockBloc(
    this._getAll,
    this._add,
    this._retrieve,
  ) : super(StockInitial()) {
    on<StockFetchList>(_onStockFetchList);
    on<StockStoreEvent>(_onStockAdd);
    on<StockSearchEvent>((event, emit) {
      query = event.value;
      search = stocks.where((stock) => stock.name!.toLowerCase().contains(query.toLowerCase())).toList();

      print(search);

      emit(StockListData(stocks: search));
    });
    on<StockToExcelEvent>(
      (event, emit) async {
        try {
          var documentDirectory = await getApplicationDocumentsDirectory();

          var filePath = await FilePicker.platform.saveFile(
            fileName: "${Convert.fromDateToString(DateTime.now())} Liste des stocks.xlsx",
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
            TextCellValue("P. total"),
          ]);

          int cpt = 1;

          for (final stock in stocks) {
            sheet.appendRow([
              IntCellValue(cpt),
              TextCellValue(stock.name!),
              IntCellValue(stock.quantity),
              IntCellValue(stock.price!),
              IntCellValue(stock.price! * stock.quantity),
            ]);

            cpt++;
          }

          var bytes = excel.save(fileName: filePath);

          var file = File(filePath);

          file.createSync(recursive: true);
          file.writeAsBytesSync(bytes!);

          emit(const StockSuccess("Exportation terminée"));
        } catch (e) {
          emit(StockError(message: e.toString()));
        }
      },
    );

    on<StockRetrieveEvent>(
      (event, emit) async {
        try {
          emit(StockLoad());
          await _retrieve(event.map);
          stocks = await _getAll();
          _search(value: query);
          emit(StockListData(stocks: search));
        } on CustomException catch (e) {
          emit(StockError(message: e.message));
        }
      },
    );
  }

  Future<void> _onStockFetchList(StockFetchList event, Emitter emit) async {
    try {
      emit(StockLoad());
      stocks = await _getAll();
      _search(value: query);
      emit(StockListData(stocks: search));
    } on CustomException catch (e) {
      emit(StockError(message: e.message));
    }
  }

  Future<void> _onStockAdd(StockStoreEvent event, Emitter emit) async {
    try {
      emit(StockLoad());
      await _add(event.map);
      stocks = await _getAll();
      _search(value: query);
      emit(StockListData(stocks: search));
    } on CustomException catch (e) {
      emit(StockError(message: e.message));
    }
  }

  Future<void> _search({required String value}) async {
    search = stocks.where((stock) => stock.name!.toLowerCase().contains(value.toLowerCase())).toList();
  }
}
