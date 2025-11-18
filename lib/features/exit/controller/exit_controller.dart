import 'package:mepov/cores/models/exit.dart';
import 'package:mepov/cores/request/exist_request.dart';

class ExitController {
  Future<void> delete(int id) async {
    await ExitRequest.delete(id);
  }

  Future<List<Exit>> getAllByStock(int stockId) async {
    return await ExitRequest.getAllByStock(stockId);
  }
}
