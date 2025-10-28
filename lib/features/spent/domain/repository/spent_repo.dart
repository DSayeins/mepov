import 'package:mepov/cores/models/spent.dart';

abstract class SpentRepo {
  Future<List<Spent>> getAll();

  Future<List<Spent>> getAllByCasher(int id);

  Future<void> store(Spent spent);

  Future<void> delete(int id);
}
