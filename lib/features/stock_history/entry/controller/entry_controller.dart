import 'package:mepov/cores/models/entry.dart';
import 'package:mepov/cores/request/entry_request.dart';

class EntryController {
  Future<void> delete(int id) async {
    await EntryRequest.delete(id);
  }

  Future<List<Entry>> getAllByStock(int stockId) async {
    return await EntryRequest.getAllByStock(stockId);
  }
}
